// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vl06_joint_top__pch.h"

//============================================================
// Constructors

Vl06_joint_top::Vl06_joint_top(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vl06_joint_top__Syms(contextp(), _vcname__, this)}
    , clk{vlSymsp->TOP.clk}
    , resetn{vlSymsp->TOP.resetn}
    , uart_rx{vlSymsp->TOP.uart_rx}
    , link_data{vlSymsp->TOP.link_data}
    , link_req{vlSymsp->TOP.link_req}
    , miso{vlSymsp->TOP.miso}
    , uart_tx{vlSymsp->TOP.uart_tx}
    , link_ack{vlSymsp->TOP.link_ack}
    , link_return{vlSymsp->TOP.link_return}
    , flash_csn{vlSymsp->TOP.flash_csn}
    , flash_sclk{vlSymsp->TOP.flash_sclk}
    , flash_mosi{vlSymsp->TOP.flash_mosi}
    , line_req{vlSymsp->TOP.line_req}
    , line_write{vlSymsp->TOP.line_write}
    , line_done{vlSymsp->TOP.line_done}
    , trap{vlSymsp->TOP.trap}
    , fault{vlSymsp->TOP.fault}
    , cnn_start{vlSymsp->TOP.cnn_start}
    , receive_enabled{vlSymsp->TOP.receive_enabled}
    , line_addr{vlSymsp->TOP.line_addr}
    , line_wdata{vlSymsp->TOP.line_wdata}
    , line_rdata{vlSymsp->TOP.line_rdata}
    , progress{vlSymsp->TOP.progress}
    , pc{vlSymsp->TOP.pc}
    , a0{vlSymsp->TOP.a0}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vl06_joint_top::Vl06_joint_top(const char* _vcname__)
    : Vl06_joint_top(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vl06_joint_top::~Vl06_joint_top() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vl06_joint_top___024root___eval_debug_assertions(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG
void Vl06_joint_top___024root___eval_static(Vl06_joint_top___024root* vlSelf);
void Vl06_joint_top___024root___eval_initial(Vl06_joint_top___024root* vlSelf);
void Vl06_joint_top___024root___eval_settle(Vl06_joint_top___024root* vlSelf);
void Vl06_joint_top___024root___eval(Vl06_joint_top___024root* vlSelf);

void Vl06_joint_top::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vl06_joint_top::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vl06_joint_top___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vl06_joint_top___024root___eval_static(&(vlSymsp->TOP));
        Vl06_joint_top___024root___eval_initial(&(vlSymsp->TOP));
        Vl06_joint_top___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vl06_joint_top___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool Vl06_joint_top::eventsPending() { return false; }

uint64_t Vl06_joint_top::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* Vl06_joint_top::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vl06_joint_top___024root___eval_final(Vl06_joint_top___024root* vlSelf);

VL_ATTR_COLD void Vl06_joint_top::final() {
    Vl06_joint_top___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vl06_joint_top::hierName() const { return vlSymsp->name(); }
const char* Vl06_joint_top::modelName() const { return "Vl06_joint_top"; }
unsigned Vl06_joint_top::threads() const { return 1; }
void Vl06_joint_top::prepareClone() const { contextp()->prepareClone(); }
void Vl06_joint_top::atClone() const {
    contextp()->threadPoolpOnClone();
}
