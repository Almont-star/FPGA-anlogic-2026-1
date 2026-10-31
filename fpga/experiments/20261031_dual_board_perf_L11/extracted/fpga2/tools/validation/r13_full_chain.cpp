/* Independent offline verification only. NOT a host inference backend.
 * Actual bf_cnn_accel RTL executes every CNN layer. C postprocessing runs native,
 * NOT RV32; DDR is a behavioral 16-byte interface, NOT physical DDR/CDC/cache.
 * Golden CNN: frozen pre-r13 C; no golden data is written into RTL outputs.
 */
#include "Vbf_cnn_accel.h"
#include "verilated.h"
extern "C" {
#include "../../firmware/bface.h"
int bf_reference_net(const Net *,int8_t *,const int8_t *,BFProgress);
}
#include <vector>
#include <string>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <cstring>
#include <chrono>
#include <memory>
#include <cstdlib>
using Bytes=std::vector<uint8_t>;
static constexpr uint32_t ARENA=0x01000000, MEMSIZE=0x04000000;
static Bytes mem(MEMSIZE,0xa5), reference_arena(BF_MAX_ARENA,0xa5);
static std::unique_ptr<Vbf_cnn_accel> dut;
static bool reference_mode=true, pending=false, pwrite=false;
static uint32_t paddr=0, prng=0x12345678;
static uint32_t pdata[4]; static int delay_left=0, latency=8;
static uint64_t sim_cycles=0,total_reads=0,total_writes=0;
double sc_time_stamp(){return double(sim_cycles)*20.0;}
static const Net *active_net; static int8_t *active_arena;
static std::string image_name;
static int net_index=0;
struct Layer {Bytes expected; uint32_t net,op;};
static std::vector<Layer> golden;
static std::vector<Bytes> golden_inputs;
static size_t golden_index=0;
static std::ofstream csv;
static void require(bool ok,const std::string &s){if(!ok)throw std::runtime_error(s);}
static Bytes readfile(const std::string &p){std::ifstream f(p,std::ios::binary);require(bool(f),"open "+p);return Bytes(std::istreambuf_iterator<char>(f),{});}
static void tick(){
    dut->clk=0;dut->eval();
    bool request=dut->line_req;bool rw=dut->line_write;uint32_t a=dut->line_addr;
    uint32_t w[4];for(int i=0;i<4;i++)w[i]=dut->line_data[i];
    dut->line_done=0;dut->line_error=0;
    if(pending){
        if(delay_left>0)--delay_left;
        else {
            if(pwrite)std::memcpy(mem.data()+paddr,pdata,16);
            else std::memcpy(&dut->line_result[0],mem.data()+paddr,16);
            dut->line_done=1;pending=false;
        }
    }
    if(request){
        require(!pending,"overlapping transaction");require((a&15)==0&&a<=MEMSIZE-16,"invalid line address");
        paddr=a;pwrite=rw;std::memcpy(pdata,w,16);pending=true;
        prng^=prng<<13;prng^=prng>>17;prng^=prng<<5;
        delay_left=latency<0?-latency:(1+prng%latency);
        if(rw)++total_writes;else ++total_reads;
    }
    dut->clk=1;dut->eval();++sim_cycles;
}
static void put(uint32_t word,uint32_t value){dut->csr_word=word;dut->csr_wdata=value;dut->csr_we=1;tick();dut->csr_we=0;tick();}
static uint32_t get(uint32_t word){dut->csr_word=word;dut->eval();return dut->csr_rdata;}
static void capture(uint32_t op){
    const Tensor *tt=(const Tensor*)((const uint8_t*)active_net+active_net->tensors);
    const Op *oo=(const Op*)((const uint8_t*)active_net+active_net->ops);
    const Tensor &t=tt[oo[op-1].out];const uint8_t *p=(const uint8_t*)active_arena+t.offset;
    Layer l;l.net=net_index;l.op=op;l.expected.assign(p,p+t.h*t.w*t.c);golden.push_back(std::move(l));
}
extern "C" int bf_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
    const Tensor *tt=(const Tensor*)((const uint8_t*)n+n->tensors);
    const Op *oo=(const Op*)((const uint8_t*)n+n->ops);
    uint32_t ni=tt[n->input].h*tt[n->input].w*tt[n->input].c;
    if(reference_mode){
        active_net=n;active_arena=arena;golden_inputs.emplace_back((const uint8_t*)input,(const uint8_t*)input+ni);
        int r=bf_reference_net(n,arena,input,capture);++net_index;return r;
    }
    require(net_index<(int)golden_inputs.size(),"unexpected network");
    require(ni==golden_inputs[net_index].size()&&!std::memcmp(input,golden_inputs[net_index].data(),ni),"preprocessing/align input mismatch");
    if(input!=arena+tt[n->input].offset)std::memcpy(arena+tt[n->input].offset,input,ni);
    auto off=[](const void *p)->uint32_t{const uint8_t *b=(const uint8_t*)p;require(b>=mem.data()&&b<mem.data()+MEMSIZE,"pointer outside DDR");return uint32_t(b-mem.data());};
    for(uint32_t i=0;i<n->nops;i++){
        const Op &o=oo[i];const Tensor &a=tt[o.a],&d=tt[o.out];
        uint32_t cfg[27]={o.kind,off(arena+a.offset),o.kind==2?off(arena+tt[o.b].offset):0,off(arena+d.offset),
            off((const uint8_t*)n+o.weights),off((const uint8_t*)n+o.bias),off((const uint8_t*)n+o.mult),off((const uint8_t*)n+o.shift),
            a.h,a.w,a.c,d.h,d.w,d.c,o.kh,o.kw,o.sh,o.sw,o.pt,o.pl,o.groups,(uint32_t)o.lo,(uint32_t)o.hi,(uint32_t)o.ma,(uint32_t)o.sa,(uint32_t)o.mb,(uint32_t)o.sb};
        require(!dut->busy&&!dut->fault,"not idle before layer");
        for(int j=0;j<27;j++)put(16+j,cfg[j]);
        uint64_t r0=total_reads,w0=total_writes;put(1,1);uint64_t begin=sim_cycles;
        while(dut->busy){tick();if(sim_cycles-begin>500000000)throw std::runtime_error("layer cycle limit");}
        uint32_t status=get(2),error=get(3),cycles=get(4),mac=get(5);
        require(!error&&!dut->fault&&status==2,"RTL status error "+std::to_string(error));
        require(!pending,"pending write after finished");
        require(golden_index<golden.size(),"missing golden");const Layer &g=golden[golden_index++];
        require(g.net==(uint32_t)net_index&&g.op==i+1,"golden order");
        require(g.expected.size()==d.h*d.w*d.c,"output length mismatch");
        const uint8_t *actual=(const uint8_t*)arena+d.offset;
        if(std::memcmp(actual,g.expected.data(),g.expected.size())){
            size_t k=0;while(k<g.expected.size()&&actual[k]==g.expected[k])++k;
            throw std::runtime_error("mismatch net="+std::to_string(net_index)+" op="+std::to_string(i+1)+" byte="+std::to_string(k)+" got="+std::to_string(actual[k])+" expected="+std::to_string(g.expected[k]));
        }
        uint64_t expect_mac=o.kind==1?uint64_t(d.h)*d.w*d.c*o.kh*o.kw*(a.c/o.groups):0;
        require(mac==expect_mac,"useful MAC mismatch");
        csv<<image_name<<','<<(BF_FRAME==112?"identity":net_index==0?"detector":"identity")<<','<<i+1<<','<<o.kind<<','<<cycles<<','<<mac<<','<<total_reads-r0<<','<<total_writes-w0<<','<<g.expected.size()<<",1\n";csv.flush();
        if(i%10==0||i+1==n->nops)std::cout<<image_name<<" net="<<net_index<<" op="<<i+1<<'/'<<n->nops<<" PASS cycles="<<cycles<<std::endl;
        if(progress)progress(i+1);
    }
    ++net_index;return 0;
}
int main(int argc,char **argv){
    try{
        require(argc>=5,"usage: model.bfb case_dir output_dir latency [case_name ...]");
        auto wall=std::chrono::steady_clock::now();latency=std::atoi(argv[4]);require(latency!=0,"latency 0");
        Bytes model=readfile(argv[1]);require(model.size()<ARENA,"model too large");std::memcpy(mem.data(),model.data(),model.size());
        require(bf_validate(model.data(),model.size())==0,"reference validate failed");
        dut.reset(new Vbf_cnn_accel);dut->resetn=0;dut->csr_we=0;dut->line_done=0;dut->line_error=0;for(int k=0;k<4;k++)dut->line_result[k]=0;
        for(int k=0;k<4;k++)tick();dut->resetn=1;tick();
        csv.open(std::string(argv[3])+"/layers.csv");csv<<"image,network,op,kind,cycles,useful_macs,read_lines,write_lines,compared_bytes,pass\n";
        std::ofstream report(std::string(argv[3])+"/cases.csv");report<<"image,layers,result_words_equal,manifest_words_equal,state,identity,warning,cycles,read_lines,write_lines\n";
        for(int arg=5;arg<argc;arg++){
            image_name=argv[arg];Bytes rgb=readfile(std::string(argv[2])+"/"+image_name+".rgb"),expected=readfile(std::string(argv[2])+"/"+image_name+".words");
            require(rgb.size()==BF_FRAME*BF_FRAME*3&&expected.size()==128,"wrong case size");
            Bytes scratch(112*112*3);BFResult ref,actual;
            golden.clear();golden_inputs.clear();golden_index=0;net_index=0;reference_mode=true;
            require(!bf_run(model.data(),rgb.data(),(int8_t*)reference_arena.data(),scratch.data(),&ref,nullptr),"oracle pipeline failed");
            require(!std::memcmp(&ref,expected.data(),128),"oracle differs from frozen manifest");
            reference_mode=false;net_index=0;uint64_t c0=sim_cycles,r0=total_reads,w0=total_writes;
            require(!bf_run(mem.data(),rgb.data(),(int8_t*)mem.data()+ARENA,scratch.data(),&actual,nullptr),"hardware pipeline failed");
            require(golden_index==golden.size(),"not all golden consumed");
            require(!std::memcmp(&actual,&ref,128),"final 32 words differ");
            report<<image_name<<','<<golden.size()<<",1,1,"<<actual.word[1]<<','<<actual.word[3]<<','<<actual.word[2]<<','<<sim_cycles-c0<<','<<total_reads-r0<<','<<total_writes-w0<<'\n';report.flush();
            std::cout<<"CASE PASS "<<image_name<<" layers="<<golden.size()<<" cycles="<<sim_cycles-c0<<" state="<<actual.word[1]<<" identity="<<actual.word[3]<<" warning="<<actual.word[2]<<std::endl;
        }
        dut->final();dut.reset();std::cout<<"FULL_CHAIN_RTL_PASS behavioral_DDR_native_C_postprocess_NOT_RV32_NOT_BOARD cycles="<<sim_cycles<<" seconds_wall="<<std::chrono::duration<double>(std::chrono::steady_clock::now()-wall).count()<<std::endl;
        return 0;
    }catch(const std::exception &e){dut.reset();std::cerr<<"FAIL "<<image_name<<" "<<e.what()<<std::endl;return 1;}
}
