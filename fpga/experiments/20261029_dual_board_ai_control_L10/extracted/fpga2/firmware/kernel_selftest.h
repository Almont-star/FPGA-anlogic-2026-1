/* Tiny deterministic operator test, NOT a substitute face model. Used only by
   SELFTEST. Real RUN exclusively reads the separately uploaded model bundle. */
typedef struct {Net n;Tensor t[5];Op o[4];int8_t dw[2];int8_t w[18];int32_t bias[2],mult[2],shift[2];int32_t nb,nm,ns;} BFTestNet;
static const BFTestNet bf_test={
 .n={.magic=NET_MAGIC,.nops=4,.ntensors=5,.input=0,.outputs={3,4,0},.nout=2,.arena_bytes=80,.tensors=offsetof(BFTestNet,t),.ops=offsetof(BFTestNet,o),.bytes=sizeof(BFTestNet)},
 .t={{.offset=0,.h=2,.w=2,.c=2,.scale_q24=1},{.offset=16,.h=2,.w=2,.c=2,.scale_q24=1},
     {.offset=32,.h=2,.w=2,.c=2,.scale_q24=1},{.offset=48,.h=2,.w=2,.c=2,.scale_q24=1},{.offset=64,.h=2,.w=2,.c=1,.scale_q24=1}},
 .o={{.kind=OP_CONV,.a=0,.out=1,.kh=1,.kw=1,.sh=1,.sw=1,.groups=2,.weights=offsetof(BFTestNet,dw),.bias=offsetof(BFTestNet,bias),.mult=offsetof(BFTestNet,mult),.shift=offsetof(BFTestNet,shift),.lo=-127,.hi=127},
     {.kind=OP_ADD,.a=0,.b=1,.out=2,.ma=1,.mb=1,.lo=-127,.hi=127},
     {.kind=OP_CLIP,.a=2,.out=3,.ma=1,.lo=0,.hi=6},
     {.kind=OP_CONV,.a=0,.out=4,.kh=3,.kw=3,.sh=1,.sw=1,.pt=1,.pl=1,.groups=1,.weights=offsetof(BFTestNet,w),.bias=offsetof(BFTestNet,nb),.mult=offsetof(BFTestNet,nm),.shift=offsetof(BFTestNet,ns),.lo=-127,.hi=127}},
 .dw={-2,3},.w={1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},.bias={1,-1},.mult={1,1},.shift={0,0},.nb=-1,.nm=1,.ns=1
};
static int bf_kernel_selftest(void){
 const int8_t x[8]={-3,1,2,4,-5,-2,7,3},expected[8]={4,3,0,6,6,0,0,6};int8_t arena[80];
 #if BF_HW_CNN
 /* Selftest uses the same RTL dispatcher, staging only its tiny fixed vector.
    Reserved r13 selftest window; never overlaps model/frame/arena. */
 BFTestNet *net=(void*)0x13e00000u;int8_t *hw_arena=(void*)0x13e10000u;
 memcpy(net,&bf_test,sizeof(bf_test));
 if(bf_accel_sync()||bf_net(&net->n,hw_arena,x,0))return 1;
 memcpy(arena,hw_arena,sizeof(arena));
#else
 if(bf_net(&bf_test.n,arena,x,0))return 1;
#endif
 for(int i=0;i<8;i++)if(arena[48+i]!=expected[i])return 2;
 for(int i=0;i<4;i++)if(arena[64+i]!=3)return 3;
 #if BF_HW_CNN
 /* r17: test negative EVEN results before ReLU can hide an error. The old
    graph only checked positive/clipped final outputs and missed r16's board
    requantization discrepancy. This is a diagnostic graph, never the model. */
 BFTestNet probe=bf_test;probe.n.nops=1;probe.dw[0]=1;probe.dw[1]=1;
 probe.bias[0]=0;probe.bias[1]=0;
 const int8_t qx[8]={-4,-3,-2,-1,0,1,2,3};
 memcpy(net,&probe,sizeof(probe));
 if(bf_accel_sync()||bf_net(&net->n,hw_arena,qx,0))return 4;
 for(int i=0;i<8;i++)if(hw_arena[16+i]!=qx[i])return 5;
 #endif
 return 0;
}
