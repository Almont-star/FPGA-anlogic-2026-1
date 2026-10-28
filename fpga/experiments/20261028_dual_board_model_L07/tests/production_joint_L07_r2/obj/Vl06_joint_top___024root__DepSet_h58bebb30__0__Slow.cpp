// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vl06_joint_top.h for the primary calling header

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top__Syms.h"
#include "Vl06_joint_top___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__stl(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vl06_joint_top___024root___eval_triggers__stl(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_triggers__stl\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered.setBit(0U, (IData)(vlSelfRef.__VstlFirstIteration));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vl06_joint_top___024root___dump_triggers__stl(vlSelf);
    }
#endif
}
