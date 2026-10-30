"""Protocol-only host replay of real firmware functions and actual VIDEO glyph scan.
CNN/DDR/MMIO timing is deliberately stubbed; this is not joint inference verification.
"""
from pathlib import Path
import hashlib,json,subprocess,datetime
VIDEO=Path(__file__).resolve().parents[1]
ROOT=VIDEO.parent
FW=ROOT/'extracted/fpga2/firmware'
OUT=VIDEO/'tests/results/cross_end_review'
OUT.mkdir(parents=True,exist_ok=True)
main=(FW/'main.c').read_text()
def function(name):
    start=main.index('static ',main.index(name)-30)
    start=main.rfind('\n',0,start)+1
    opening=main.index('{',main.index(name,start))
    depth=1;at=opening+1
    while depth:
        depth+=(main[at]=='{')-(main[at]=='}');at+=1
    return main[start:at]+'\n'
selected=['p16(', 'send_bytes(', 'send_link(', 'fault_notice(', 'ack(', 'gpio_frame(']
prefix=r"""
#include "bface.h"
#include "l06_result.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static uint32_t regs[8],hw,model_ready=1,last_id,last_crc,have_last,fault_state=4,last_fault_notice,image_ready,image_crc;
static uint8_t wire[43200],frame[442368],bundle[128],scratch[16],arena[16];
static uint8_t cached_ack[16],cached_result[40],stream[256];
static unsigned sent,runs;static uint32_t now=100000000,actual_crc;static int fail_run;
#define LINK(i) regs[i]
#define MMIO(a) hw
#define HW_STATUS 0
#define WIRE wire
#define FRAME frame
#define BUNDLE bundle
#define SCRATCH scratch
#define ARENA ((int8_t*)arena)
static uint64_t cycles(void){return now;}
static uint32_t cycle32(void){return now;}
static void bf_accel_set_deadline(uint32_t x){(void)x;}
static void progress(uint32_t x){(void)x;}
static void linkbyte(uint8_t b){if(sent>=sizeof(stream))abort();stream[sent++]=b;}
static void p32(uint8_t *p,uint32_t x){for(int i=0;i<4;i++)p[i]=(uint8_t)(x>>(8*i));}
uint32_t bf_crc32(const void *p,uint32_t n){(void)p;(void)n;return actual_crc;}
void l06_letterbox(const uint8_t *a,uint8_t *b){(void)a;(void)b;}
int l06_bbox(const int32_t a[4],uint16_t b[4]){(void)a;b[0]=10;b[1]=20;b[2]=30;b[3]=40;return 0;}
int bf_run_verified(const void *b,const uint8_t *f,int8_t *a,uint8_t *s,BFResult *r,BFProgress p,uint32_t c){
 (void)b;(void)f;(void)a;(void)s;(void)p;(void)c;runs++;
 r->word[1]=BF_REGISTERED;r->word[3]=1;r->word[4]=25000;r->word[19]=27000;r->word[20]=65534;if(fail_run){r->word[1]=BF_SYSTEM_ERROR;return -1;}return 0;
}
static int samebytes(const uint8_t *a,const uint8_t *b,unsigned n){for(unsigned i=0;i<n;i++)if(a[i]!=b[i])return 0;return 1;}
static void check(int ok,const char *s){if(!ok){fprintf(stderr,"FAIL %s\n",s);exit(1);}}
static void prepare(uint32_t id,uint32_t crc){regs[0]=4;regs[1]=id;regs[2]=actual_crc=crc;regs[3]=2;sent=0;}
"""
tail=r"""
int main(void){
 uint8_t save[56];
 image_ready=1;image_crc=0xdeadbeef;prepare(7,0x11223344);gpio_frame();check(image_ready==0&&image_crc==0,"GPIO image invalidates stale host image");check(runs==1&&sent==56&&stream[0]==0xd3&&stream[1]==0x91&&stream[16]==0xd3&&stream[17]==0xa4&&stream[20]==1&&stream[21]==1,"normal ACK+result");
 check(stream[40]==0xfe&&stream[41]==0xff&&regs[6]==3,"full margin and enable");memcpy(save,stream,56);
 prepare(7,0x11223344);gpio_frame();check(runs==1&&sent==56&&samebytes(save,stream,56),"same ID same CRC exact cache replay");
 prepare(7,0x55667788);gpio_frame();check(runs==1&&sent==56&&stream[20]==5&&stream[23]==1&&stream[48]==0x88,"same ID changed CRC link fault, no inference");
 prepare(7,0x11223344);gpio_frame();check(runs==1&&samebytes(save,stream,56),"conflict does not poison cache");
 prepare(8,0x11223344);gpio_frame();check(runs==2&&stream[20]==1,"next ID executes");
 prepare(9,0x12345678);actual_crc=0;gpio_frame();check(runs==2&&stream[20]==5,"readback CRC mismatch rejects inference");
 prepare(10,0x12345678);fail_run=1;gpio_frame();check(runs==3&&stream[20]==6&&stream[23]==1&&model_ready==0&&regs[6]==4,"bound inference fault ACK+result disables receiver");
 sent=0;fault_notice();check(sent==40&&stream[4]==6&&stream[7]==0x80,"unsolicited inference notice");
 for(unsigned i=8;i<36;i++)check(stream[i]==0,"fault semantic payload zero");
 sent=0;model_ready=0;fault_state=4;now+=50000001;fault_notice();check(sent==40&&stream[4]==4&&stream[7]==0x80,"model update/boot fault notice");
 sent=0;fault_notice();check(sent==0,"fault notice throttle");
 puts("PASS firmware_protocol_host actual gpio_frame/cache/ack/codec; CNN/DDR/MMIO are test doubles");return 0;
}
"""
# Extract selected production functions; linkbyte and compute interfaces are explicit host doubles.
harness=OUT/'firmware_protocol_host.c'
harness.write_text(prefix+'\n'.join(function(x) for x in selected)+tail)
# Test every rendered letter cell, including the underscore and final o in zhoujinhao.
base=(VIDEO/'tests/tb_video_overlay_v4.v').read_text()
head=base[:base.index(' initial begin\n')].replace('tb_video_overlay_v4','tb_video_glyph_scan')
font={
'a':'00000 00000 01110 00001 01111 10001 01111',
'i':'00100 00000 01100 00100 00100 00100 01110',
'_':'00000 00000 00000 00000 00000 00000 11111',
't':'01000 01000 11100 01000 01000 01001 00110',
'e':'00000 00000 01110 10001 11111 10000 01111',
's':'00000 00000 01111 10000 01110 00001 11110',
'w':'00000 00000 10001 10001 10101 11011 10001',
'n':'00000 00000 11110 10001 10001 10001 10001',
'g':'00000 00000 01111 10001 01111 00001 01110',
'y':'00000 00000 10001 10001 01111 00001 01110',
'o':'00000 00000 01110 10001 10001 10001 01110',
'z':'00000 00000 11111 00010 00100 01000 11111',
'h':'10000 10000 11110 10001 10001 10001 10001',
'u':'00000 00000 10001 10001 10001 10011 01101',
'j':'00010 00000 00110 00010 00010 10010 01100',
}
body=[' initial begin','repeat(4)@(negedge clk);rst=1;fresh=1;state=1;']
pixels=0
for identity,name in enumerate(['ai_test','wangyao','zhoujinhao'],1):
    body += [f'id={identity};warning={int(identity!=1)};frame;frame;']
    color="24'h20ff40" if identity==1 else "24'hff3030"
    for index,ch in enumerate(name):
        rows=font[ch].split()
        for y,row in enumerate(rows):
            for x,bit in enumerate(row):
                expected=color if bit=='1' else "24'h123456"
                body += [f'sample({24+(index+3)*16+x*2},{96+y*2},{expected});']
                pixels+=1
body += [f'$display("PASS tb_video_glyph_scan 3 full names; {pixels} glyph pixels");$finish;end',
         'initial begin#2000000;$fatal(1,"timeout");end','endmodule']
glyph=OUT/'tb_video_glyph_scan.v';glyph.write_text(head+'\n'.join(body))
commands=[['C:/Program Files/mingw64/bin/gcc.exe','-std=c11','-Wall','-Wextra','-Werror','-I',str(FW),str(harness),str(FW/'l06_result.c'),'-o',str(OUT/'firmware_protocol_host.exe')],
 [str(OUT/'firmware_protocol_host.exe')],
 ['C:/iverilog/bin/iverilog.exe','-g2012','-s','tb_video_glyph_scan','-o',str(OUT/'glyph.vvp'),str(glyph),str(VIDEO/'rtl/cnn_roi_overlay.v')],
 ['C:/iverilog/bin/vvp.exe',str(OUT/'glyph.vvp')]]
report={'passed':True,'utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'commands':[],'glyph_pixels':pixels,'scope':'Protocol unit replay with compute/MMIO doubles plus actual video glyph rendering; not actual CNN joint simulation.'}
for i,c in enumerate(commands):
    run=subprocess.run(c,capture_output=True,text=True,timeout=180)
    log=OUT/f'{i}.log';log.write_text(run.stdout+run.stderr)
    report['commands'].append({'command':c,'exit_code':run.returncode,'log':str(log.relative_to(ROOT))})
    print(i,run.returncode,run.stdout+run.stderr)
    if run.returncode:
        report['passed']=False
        break  # Never execute a binary left over from an earlier successful compile.
inputs=[Path(__file__),harness,glyph,VIDEO/'tests/tb_video_overlay_v4.v',FW/'main.c',FW/'pipeline.c',FW/'bface.h',FW/'string.h',FW/'l06_result.c',FW/'l06_result.h',ROOT/'extracted/fpga2/fpga/rtl/l06_link.v',ROOT/'extracted/fpga2/fpga/rtl/l06_gpio_byte_rx.v',ROOT/'extracted/fpga2/fpga/rtl/image_frame_rx.v',*(VIDEO/'rtl'/n for n in ['cnn_result_rx.v','image_frame_tx.v','cnn_roi_overlay.v','image_snapshot.v'])]
report['sources']={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs}
(OUT/'summary.json').write_text(json.dumps(report,indent=2)+'\n')
if not report['passed']:raise SystemExit(1)
