/* Fault injection in the OFFLINE oracle boundary only. Not a board build unit. */
#define bf_accel_net oracle_bf_accel_net
#include "native_cnn.c"
#undef bf_accel_net
static uint32_t fail_call,call_count;
static int fault_code;
void l06_inject_failure(uint32_t at,int code){fail_call=at;call_count=0;fault_code=code;}
int bf_accel_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
 if(++call_count==fail_call)return fault_code;
 return oracle_bf_accel_net(n,arena,input,progress);
}
uint32_t l06_network_calls(void){return call_count;}
