// Called once per CPU cycle. Event-driven 50MHz / 133.333MHz clocks, phase offset.
// Sample pAXI handshakes BEFORE edge evaluation; memory never drives CPU line bus.
static uint64_t next_cedge=10000,next_dedge=1250;
static bool c_level=false,d_level=false,have_aw=false,have_ar=false,read_active=false;
static uint32_t held_aw=0,held_ar=0;
static int read_delay=0;
static uint32_t rng(){random_state^=random_state<<13;random_state^=random_state>>17;random_state^=random_state<<5;return random_state;}
static void tick(){
 for(;;){
  bool ce=next_cedge<=next_dedge,de=next_dedge<=next_cedge;
  bool cp=ce&&!c_level,dp=de&&!d_level,df=de&&d_level;
  bool accept_aw=dp&&dut->awvalid&&dut->awready;
  bool accept_w=dp&&dut->wvalid&&dut->wready;
  bool accept_ar=dp&&dut->arvalid&&dut->arready;
  bool accept_r=dp&&dut->drvalid&&dut->rready;
  uint32_t aw=dut->awaddr,ar=dut->araddr,w[4];std::memcpy(w,&dut->dwdata[0],16);
  if(ce){c_level=!c_level;dut->clk=c_level;next_cedge+=10000;}
  if(de){d_level=!d_level;dut->dclk=d_level;next_dedge+=3750;}
  if(df){
   // Deterministic randomized independent backpressure, including long stalls.
   dut->awready=!have_aw&&((rng()&7)<3);
   dut->wready=have_aw&&((rng()&7)<2);
   dut->arready=!have_ar&&((rng()&7)<3);
   if(have_ar&&!read_active&&read_delay==0){
    std::memcpy(&dut->drdata[0],mem.data()+held_ar,16);read_active=true;
   }
   dut->drvalid=read_active;
  }
  dut->eval();
  if(dp){
   if(have_ar&&read_delay>0)--read_delay;
   if(accept_aw){check(!have_aw&&!have_ar,"overlap pAXI write address");held_aw=aw<<1;check(!(held_aw&15)&&held_aw<=mem.size()-16,"pAXI AW word address");have_aw=true;}
   if(accept_w){check(have_aw,"pAXI W before AW");check(dut->wmask==0&&dut->wlast,"pAXI mask/last");std::memcpy(mem.data()+held_aw,w,16);have_aw=false;++writes;}
   if(accept_ar){check(!have_ar&&!have_aw,"overlap pAXI read address");held_ar=ar<<1;check(!(held_ar&15)&&held_ar<=mem.size()-16,"pAXI AR word address");have_ar=true;read_delay=2+(rng()&15);++reads;}
   if(accept_r){check(have_ar&&read_active,"unsolicited pAXI read");have_ar=false;read_active=false;}
  }
  if(cp){
   ++cycles;check(!dut->trap&&!dut->fault,"SoC/bridge fault progress="+std::to_string(dut->progress));
   bool tx=dut->uart_tx;
   if(rx_bit<0){if(prev_tx&&!tx){rx_bit=0;rx_wait=81;rx_shift=0;}}
   else if(--rx_wait==0){if(rx_bit<8){rx_shift|=(uint8_t(tx)<<rx_bit);++rx_bit;rx_wait=54;}else{check(tx,"UART bad stop");rx.push_back(rx_shift);rx_bit=-1;}}
   prev_tx=tx;
   if(cycles%100000000==0)std::cout<<"BRIDGE_PROGRESS cpu_cycles="<<cycles<<" layer="<<dut->progress<<" reads="<<reads<<" writes="<<writes<<std::endl;
   return;
  }
 }
}
