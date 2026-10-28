// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vl06_joint_top.h for the primary calling header

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top___024root.h"

void Vl06_joint_top___024root___eval_triggers__act(Vl06_joint_top___024root* vlSelf);
void Vl06_joint_top___024root___eval_act(Vl06_joint_top___024root* vlSelf);

bool Vl06_joint_top___024root___eval_phase__act(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_phase__act\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    VlTriggerVec<1> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vl06_joint_top___024root___eval_triggers__act(vlSelf);
    __VactExecute = vlSelfRef.__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelfRef.__VactTriggered, vlSelfRef.__VnbaTriggered);
        vlSelfRef.__VnbaTriggered.thisOr(vlSelfRef.__VactTriggered);
        Vl06_joint_top___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

void Vl06_joint_top___024root___eval_nba(Vl06_joint_top___024root* vlSelf);

bool Vl06_joint_top___024root___eval_phase__nba(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_phase__nba\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelfRef.__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vl06_joint_top___024root___eval_nba(vlSelf);
        vlSelfRef.__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__ico(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG
bool Vl06_joint_top___024root___eval_phase__ico(Vl06_joint_top___024root* vlSelf);
#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__nba(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__act(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG

void Vl06_joint_top___024root___eval(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ __VicoIterCount;
    CData/*0:0*/ __VicoContinue;
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VicoIterCount = 0U;
    vlSelfRef.__VicoFirstIteration = 1U;
    __VicoContinue = 1U;
    while (__VicoContinue) {
        if (VL_UNLIKELY(((0x64U < __VicoIterCount)))) {
#ifdef VL_DEBUG
            Vl06_joint_top___024root___dump_triggers__ico(vlSelf);
#endif
            VL_FATAL_MT("C:\\Users\\35087\\Desktop\\FPGA-anlogic-2026-1\\fpga\\experiments\\20261028_dual_board_model_L07\\tests\\production_joint_L07_r2\\l06_joint_top.v", 2, "", "Input combinational region did not converge.");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        __VicoContinue = 0U;
        if (Vl06_joint_top___024root___eval_phase__ico(vlSelf)) {
            __VicoContinue = 1U;
        }
        vlSelfRef.__VicoFirstIteration = 0U;
    }
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY(((0x64U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vl06_joint_top___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("C:\\Users\\35087\\Desktop\\FPGA-anlogic-2026-1\\fpga\\experiments\\20261028_dual_board_model_L07\\tests\\production_joint_L07_r2\\l06_joint_top.v", 2, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelfRef.__VactIterCount = 0U;
        vlSelfRef.__VactContinue = 1U;
        while (vlSelfRef.__VactContinue) {
            if (VL_UNLIKELY(((0x64U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                Vl06_joint_top___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("C:\\Users\\35087\\Desktop\\FPGA-anlogic-2026-1\\fpga\\experiments\\20261028_dual_board_model_L07\\tests\\production_joint_L07_r2\\l06_joint_top.v", 2, "", "Active region did not converge.");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactContinue = 0U;
            if (Vl06_joint_top___024root___eval_phase__act(vlSelf)) {
                vlSelfRef.__VactContinue = 1U;
            }
        }
        if (Vl06_joint_top___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vl06_joint_top___024root___eval_debug_assertions(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_debug_assertions\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.clk & 0xfeU)))) {
        Verilated::overWidthError("clk");}
    if (VL_UNLIKELY(((vlSelfRef.resetn & 0xfeU)))) {
        Verilated::overWidthError("resetn");}
    if (VL_UNLIKELY(((vlSelfRef.uart_rx & 0xfeU)))) {
        Verilated::overWidthError("uart_rx");}
    if (VL_UNLIKELY(((vlSelfRef.link_req & 0xfeU)))) {
        Verilated::overWidthError("link_req");}
    if (VL_UNLIKELY(((vlSelfRef.miso & 0xfeU)))) {
        Verilated::overWidthError("miso");}
    if (VL_UNLIKELY(((vlSelfRef.line_done & 0xfeU)))) {
        Verilated::overWidthError("line_done");}
}
#endif  // VL_DEBUG
