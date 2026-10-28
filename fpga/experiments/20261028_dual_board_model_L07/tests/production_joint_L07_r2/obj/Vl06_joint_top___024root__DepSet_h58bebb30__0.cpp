// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vl06_joint_top.h for the primary calling header

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top__Syms.h"
#include "Vl06_joint_top___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__ico(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG

void Vl06_joint_top___024root___eval_triggers__ico(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_triggers__ico\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VicoTriggered.setBit(0U, (IData)(vlSelfRef.__VicoFirstIteration));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vl06_joint_top___024root___dump_triggers__ico(vlSelf);
    }
#endif
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__act(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG

void Vl06_joint_top___024root___eval_triggers__act(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_triggers__act\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered.setBit(0U, ((IData)(vlSelfRef.clk) 
                                          & (~ (IData)(vlSelfRef.__Vtrigprevexpr___TOP__clk__0))));
    vlSelfRef.__Vtrigprevexpr___TOP__clk__0 = vlSelfRef.clk;
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vl06_joint_top___024root___dump_triggers__act(vlSelf);
    }
#endif
}
