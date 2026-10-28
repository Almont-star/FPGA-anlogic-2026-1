// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vl06_joint_top.h for the primary calling header

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top___024root.h"

VL_ATTR_COLD void Vl06_joint_top___024root___eval_static(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_static\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vtrigprevexpr___TOP__clk__0 = vlSelfRef.clk;
}

VL_ATTR_COLD void Vl06_joint_top___024root___eval_initial__TOP(Vl06_joint_top___024root* vlSelf);

VL_ATTR_COLD void Vl06_joint_top___024root___eval_initial(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_initial\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vl06_joint_top___024root___eval_initial__TOP(vlSelf);
}

extern const VlWide<33>/*1055:0*/ Vl06_joint_top__ConstPool__CONST_hc5033cb9_0;

VL_ATTR_COLD void Vl06_joint_top___024root___eval_initial__TOP(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_initial__TOP\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ l06_joint_top__DOT__soc__DOT__i;
    l06_joint_top__DOT__soc__DOT__i = 0;
    // Body
    l06_joint_top__DOT__soc__DOT__i = 0U;
    while (VL_GTS_III(32, 0x2000U, l06_joint_top__DOT__soc__DOT__i)) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__bram[(0x1fffU 
                                                      & l06_joint_top__DOT__soc__DOT__i)] = 0U;
        l06_joint_top__DOT__soc__DOT__i = ((IData)(1U) 
                                           + l06_joint_top__DOT__soc__DOT__i);
    }
    VL_READMEM_N(true, 32, 8192, 0, VL_CVT_PACK_STR_NW(33, Vl06_joint_top__ConstPool__CONST_hc5033cb9_0)
                 ,  &(vlSelfRef.l06_joint_top__DOT__soc__DOT__bram)
                 , 0, ~0ULL);
}

VL_ATTR_COLD void Vl06_joint_top___024root___eval_final(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_final\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__stl(Vl06_joint_top___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vl06_joint_top___024root___eval_phase__stl(Vl06_joint_top___024root* vlSelf);

VL_ATTR_COLD void Vl06_joint_top___024root___eval_settle(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_settle\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ __VstlIterCount;
    CData/*0:0*/ __VstlContinue;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    __VstlContinue = 1U;
    while (__VstlContinue) {
        if (VL_UNLIKELY(((0x64U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            Vl06_joint_top___024root___dump_triggers__stl(vlSelf);
#endif
            VL_FATAL_MT("C:\\Users\\35087\\Desktop\\FPGA-anlogic-2026-1\\fpga\\experiments\\20261028_dual_board_model_L07\\tests\\production_joint_L07_r2\\l06_joint_top.v", 2, "", "Settle region did not converge.");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        __VstlContinue = 0U;
        if (Vl06_joint_top___024root___eval_phase__stl(vlSelf)) {
            __VstlContinue = 1U;
        }
        vlSelfRef.__VstlFirstIteration = 0U;
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__stl(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___dump_triggers__stl\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VstlTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VstlTriggered.word(0U))) {
        VL_DBG_MSGF("         'stl' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vl06_joint_top___024root___stl_sequent__TOP__0(Vl06_joint_top___024root* vlSelf);

VL_ATTR_COLD void Vl06_joint_top___024root___eval_stl(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_stl\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered.word(0U))) {
        Vl06_joint_top___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD void Vl06_joint_top___024root___stl_sequent__TOP__0(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___stl_sequent__TOP__0\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ l06_joint_top__DOT__ev;
    l06_joint_top__DOT__ev = 0;
    IData/*31:0*/ l06_joint_top__DOT__soc__DOT__accel_rdata;
    l06_joint_top__DOT__soc__DOT__accel_rdata = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0;
    l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts = 0;
    QData/*63:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 = 0;
    QData/*63:0*/ l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed;
    l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed = 0;
    // Body
    vlSelfRef.pc = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc;
    vlSelfRef.a0 = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
        [0xaU];
    vlSelfRef.receive_enabled = vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si 
        = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                    >> 4U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs1 
        = VL_SHIFTR_QQI(64,64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1, 1U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs2 
        = VL_SHIFTL_QQI(64,64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2, 1U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__conv_vector 
        = ((0U == (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                   [0xdU])) & (0U == (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [3U])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elem_vector 
        = ((0U == (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                   [1U])) & ((0U == (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [3U])) & ((2U 
                                                != 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0U]) 
                                               | (0U 
                                                  == 
                                                  (0xfU 
                                                   & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [2U])))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address 
        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane_product 
        = (0xffffU & ((0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                       [8U]) * (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                [9U])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane_product 
        = (0xffffU & ((0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                       [0xbU]) * (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                  [0xcU])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane_product 
        = (0x3fU & ((7U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                     [0xeU]) * (7U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                [0xfU])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_busy 
        = (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state));
    vlSelfRef.flash_mosi = (1U & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift) 
                                  >> 7U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1 
        = ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
           [vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1]
            : 0U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2 
        = ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
           [vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2]
            : 0U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx_count 
        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw) 
                    - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr)));
    vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_fault 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pending)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_ready 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready) 
           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__start 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__pcpi_wait_q)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_byte_offset 
        = VL_MULS_III(32, VL_EXTENDS_II(32,20, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_pixel), 
                      VL_EXTENDS_II(32,12, (0x7ffU 
                                            & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0xaU])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements_product 
        = (0x3ffffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane) 
                         * (0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xaU])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_elements_product 
        = (0x3ffffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane) 
                         * (0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xdU])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms_product 
        = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane) 
                      * (((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                           [0x14U] == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                           [0xaU]) & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0xdU] == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0xaU])) ? 1U
                          : (0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                             [0xaU]))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_bytes 
        = (0x7ffffffU & ((0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                          [0xdU]) * (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_sum 
        = ((((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first 
                                         >> 0x1fU))))) 
             << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first))) 
           + (((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                                           >> 0x1fU))))) 
               << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__restored 
        = ((((((((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                          >> 0x1fU)) ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                        & (0U != (0x7fffffffU 
                                                  & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                << 0x1fU) | (0x40000000U & (((IData)(
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                      >> 0x1eU)) 
                                             ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                & (0U 
                                                   != 
                                                   (0x3fffffffU 
                                                    & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                            << 0x1eU))) 
              | ((0x20000000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                           >> 0x1dU)) 
                                  ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                     & (0U != (0x1fffffffU 
                                               & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                 << 0x1dU)) | (0x10000000U 
                                               & (((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                            >> 0x1cU)) 
                                                   ^ 
                                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                    & (0U 
                                                       != 
                                                       (0xfffffffU 
                                                        & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                  << 0x1cU)))) 
             | (((0x8000000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                          >> 0x1bU)) 
                                 ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                    & (0U != (0x7ffffffU 
                                              & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                << 0x1bU)) | (0x4000000U 
                                              & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                           >> 0x1aU)) 
                                                  ^ 
                                                  ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                   & (0U 
                                                      != 
                                                      (0x3ffffffU 
                                                       & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                 << 0x1aU))) 
                | ((0x2000000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                            >> 0x19U)) 
                                   ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                      & (0U != (0x1ffffffU 
                                                & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                  << 0x19U)) | (0x1000000U 
                                                & (((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                             >> 0x18U)) 
                                                    ^ 
                                                    ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                     & (0U 
                                                        != 
                                                        (0xffffffU 
                                                         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                   << 0x18U))))) 
            | ((((0x800000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                         >> 0x17U)) 
                                ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                   & (0U != (0x7fffffU 
                                             & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                               << 0x17U)) | (0x400000U 
                                             & (((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                          >> 0x16U)) 
                                                 ^ 
                                                 ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                  & (0U 
                                                     != 
                                                     (0x3fffffU 
                                                      & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                << 0x16U))) 
                | ((0x200000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                           >> 0x15U)) 
                                  ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                     & (0U != (0x1fffffU 
                                               & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                 << 0x15U)) | (0x100000U 
                                               & (((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                            >> 0x14U)) 
                                                   ^ 
                                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                    & (0U 
                                                       != 
                                                       (0xfffffU 
                                                        & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                  << 0x14U)))) 
               | (((0x80000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                          >> 0x13U)) 
                                 ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                    & (0U != (0x7ffffU 
                                              & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                << 0x13U)) | (0x40000U 
                                              & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                           >> 0x12U)) 
                                                  ^ 
                                                  ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                   & (0U 
                                                      != 
                                                      (0x3ffffU 
                                                       & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                 << 0x12U))) 
                  | ((0x20000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                            >> 0x11U)) 
                                   ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                      & (0U != (0x1ffffU 
                                                & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                  << 0x11U)) | (0x10000U 
                                                & (((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                             >> 0x10U)) 
                                                    ^ 
                                                    ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                     & (0U 
                                                        != 
                                                        (0xffffU 
                                                         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                   << 0x10U)))))) 
           | (((((0x8000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                       >> 0xfU)) ^ 
                              ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                               & (0U != (0x7fffU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                             << 0xfU)) | (0x4000U & 
                                          (((IData)(
                                                    (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                     >> 0xeU)) 
                                            ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                               & (0U 
                                                  != 
                                                  (0x3fffU 
                                                   & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                           << 0xeU))) 
                | ((0x2000U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                         >> 0xdU)) 
                                ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                   & (0U != (0x1fffU 
                                             & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                               << 0xdU)) | (0x1000U 
                                            & (((IData)(
                                                        (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                         >> 0xcU)) 
                                                ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                   & (0U 
                                                      != 
                                                      (0xfffU 
                                                       & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                               << 0xcU)))) 
               | (((0x800U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                        >> 0xbU)) ^ 
                               ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                & (0U != (0x7ffU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                              << 0xbU)) | (0x400U & 
                                           (((IData)(
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                      >> 0xaU)) 
                                             ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                & (0U 
                                                   != 
                                                   (0x3ffU 
                                                    & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                            << 0xaU))) 
                  | ((0x200U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                          >> 9U)) ^ 
                                 ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                  & (0U != (0x1ffU 
                                            & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                << 9U)) | (0x100U & 
                                           (((IData)(
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                      >> 8U)) 
                                             ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                & (0U 
                                                   != 
                                                   (0xffU 
                                                    & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                            << 8U))))) 
              | ((((0x80U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                       >> 7U)) ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                  & (0U 
                                                     != 
                                                     (0x7fU 
                                                      & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                             << 7U)) | (0x40U & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                           >> 6U)) 
                                                  ^ 
                                                  ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                   & (0U 
                                                      != 
                                                      (0x3fU 
                                                       & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                 << 6U))) 
                  | ((0x20U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                         >> 5U)) ^ 
                                ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                 & (0U != (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                               << 5U)) | (0x10U & (
                                                   ((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                             >> 4U)) 
                                                    ^ 
                                                    ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                     & (0U 
                                                        != 
                                                        (0xfU 
                                                         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                                   << 4U)))) 
                 | (((8U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                      >> 3U)) ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                 & (0U 
                                                    != 
                                                    (7U 
                                                     & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                            << 3U)) | (4U & (((IData)(
                                                      (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                                       >> 2U)) 
                                              ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                 & (0U 
                                                    != 
                                                    (3U 
                                                     & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))))) 
                                             << 2U))) 
                    | ((2U & (((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                                        >> 1U)) ^ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative) 
                                                   & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted))) 
                              << 1U)) | (1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted)))))));
    vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_frame_crc 
        = (0xffU & VL_SHIFTR_III(8,32,32, (~ vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc), 
                                 VL_SHIFTL_III(32,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index), 3U)));
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx_count 
        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw) 
                    - (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rr)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write 
        = ((IData)(vlSelfRef.resetn) & ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
                                        & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata)));
    vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_block_header 
        = (0xffU & ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                     ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index)
                     : ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                         ? ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index) 
                            >> 8U) : ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                                       ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length)
                                       : ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length) 
                                          >> 8U)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhu)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ix 
        = (0x7ffU & ((((2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x11U]) ? ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x) 
                                    << 1U) : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)) 
                      + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx)) 
                     - (7U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x13U])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_offset 
        = (0xffffffU & ((0xfffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob) 
                                   + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))) 
                        * (0xfffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd = 0U;
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wr;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_rd;
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wr;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_rd;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__next_pc 
        = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) 
            & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store))
            ? (0xfffffffeU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out)
            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_rdcycle_rdcycleh_rdinstr_rdinstrh 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh) 
              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr) 
                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read 
        = ((IData)(vlSelfRef.resetn) & ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
                                        & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                                           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch) 
                                              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri 
        = (0xffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy)
                     ? (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi)
                     : ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))
                         ? (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                            >> 4U) : (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                      >> 4U))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    if ((0x40U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 1U;
        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store) 
                    & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 1U;
        }
    }
    if (vlSelfRef.resetn) {
        if ((((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)) 
              & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done)) 
             & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
        }
    }
    if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb = 0xfU;
    } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata 
            = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                << 0x10U) | (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb 
            = ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                ? 0xcU : 3U);
    } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata 
            = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                << 0x18U) | ((0xff0000U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                                           << 0x10U)) 
                             | ((0xff00U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                                            << 8U)) 
                                | (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb 
            = (0xfU & ((IData)(1U) << (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)));
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_byte_ok 
        = (((8U <= (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index)) 
            & (0xbU >= (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
              == ([&]() {
                    vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index 
                        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index;
                    vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__Vfuncout 
                        = (((((((((4U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                  | (5U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                 | (6U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                | (7U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                               | ((0xcU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                  || (0x18U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))) 
                              | ((0xdU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                 || (0x19U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))) 
                             | ((0xeU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                || (0x1aU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))) 
                            | ((0xfU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                               || (0x1bU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))))
                            ? ((4U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                ? 2U : ((5U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                         ? 0x20U : 
                                        ((6U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                          ? 1U : ((7U 
                                                   == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                   ? 0U
                                                   : 
                                                  (((0xcU 
                                                     == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                                    || (0x18U 
                                                        == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))
                                                    ? 0U
                                                    : 
                                                   (((0xdU 
                                                      == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                                     || (0x19U 
                                                         == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))
                                                     ? 5U
                                                     : 
                                                    (((0xeU 
                                                       == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                                      || (0x1aU 
                                                          == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))
                                                      ? 0xd0U
                                                      : 2U)))))))
                            : (((((((((0x10U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)) 
                                      | (0x11U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                     | (0x12U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                    | (0x13U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                   | (0x1cU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                  | (0x1dU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                 | (0x1eU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))) 
                                | (0x1fU == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index)))
                                ? ((0x10U == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                    ? 0xa0U : ((0x11U 
                                                == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                ? 0U
                                                : (
                                                   (0x12U 
                                                    == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                    ? 0x5aU
                                                    : 
                                                   ((0x13U 
                                                     == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                     ? 0U
                                                     : 
                                                    ((0x1cU 
                                                      == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                      ? 0xc0U
                                                      : 
                                                     ((0x1dU 
                                                       == (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index))
                                                       ? 0xa8U
                                                       : 0U))))))
                                : 0U));
                }(), (IData)(vlSelfRef.__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__Vfuncout))));
    vlSelfRef.l06_joint_top__DOT__link__DOT__accept 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pending)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fast_mac 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise)) 
           & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside) 
              & ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci)) 
                  < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                  [0xaU]) & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid) 
                             & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_tag 
                                == (0x3fffffU & (((IData)(1U) 
                                                  + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address) 
                                                 >> 4U)))))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__iy 
        = (0x7ffU & ((((2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x10U]) ? ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y) 
                                    << 1U) : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y)) 
                      + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ky)) 
                     - (7U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x12U])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata = 0U;
    if ((0x40U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata 
                = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
                   + ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_compr)
                       ? 2U : 4U));
        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store) 
                    & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu)
                    ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_q
                    : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out);
        }
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_offset 
        = (0x7ffffffU & ((0xffffU & (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y) 
                                      * (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                         [0xcU])) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x))) 
                         * (0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xdU])));
    VL_SHIFTR_WWI(128,128,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                  VL_SHIFTL_III(32,32,32, (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__hit 
        = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[
            (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                   >> 9U))] >> (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                         >> 4U))) & 
           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__tag
            [(0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                       >> 4U))] == (0x3fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                               >> 0xcU))));
    l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
        = ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2
            : 0ULL);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[1U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                                                  >> 8U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[2U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                                                  >> 0x10U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[3U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                                               >> 0x18U))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[4U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[5U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                                                  >> 8U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[6U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                                                  >> 0x10U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[7U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                                               >> 0x18U))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[8U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[9U] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                                                  >> 8U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xaU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                                                  >> 0x10U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xbU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                                               >> 0x18U))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xcU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xdU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                                                  >> 8U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xeU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (0xffU 
                                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                                                  >> 0x10U)))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[0xfU] 
        = (0xffffU & VL_MULS_III(16, (0xffffU & VL_EXTENDS_II(16,8, 
                                                              (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                                               >> 0x18U))), 
                                 (0xffffU & VL_EXTENDS_II(16,8, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__wq)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__ready = 
        ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready) 
         | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_ready));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid) 
           & (4U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                     >> 0x1aU)));
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq 
        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
           == vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts 
        = VL_LTS_III(32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu 
        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
           < vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid) 
           & (IData)(vlSelfRef.resetn));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__rx_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw) 
           != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_ready 
        = (0x10U != (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw) 
                              - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr))));
    vlSelfRef.l06_joint_top__DOT__link__DOT__tx_ready 
        = (0x10U != (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw) 
                              - (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap 
        = (1U & (~ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui) 
                    | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc) 
                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal) 
                          | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr) 
                              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_beq) 
                                 | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bne) 
                                    | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_blt) 
                                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bge) 
                                          | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bltu) 
                                             | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bgeu) 
                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lb) 
                                                   | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lh) 
                                                      | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lw) 
                                                         | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lbu) 
                                                            | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lhu) 
                                                               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sb) 
                                                                  | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sh) 
                                                                     | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sw) 
                                                                        | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_addi) 
                                                                           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti) 
                                                                              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xori) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ori) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_andi) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_add) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll) 
                                                                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt) 
                                                                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu))))))))))))))))))))))))))))) 
                             | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xor) 
                                | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl) 
                                   | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra) 
                                      | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_or) 
                                         | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_and) 
                                            | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle) 
                                               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh) 
                                                  | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr) 
                                                     | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh) 
                                                        | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_fence) 
                                                           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_getq) 
                                                              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_setq) 
                                                                 | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr) 
                                                                    | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_maskirq) 
                                                                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_timer) 
                                                                          | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_waitirq))))))))))))))))))))));
    vlSelfRef.fault = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault) 
                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__address_fault) 
                          | ((IData)(vlSelfRef.trap) 
                             | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal) 
                                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault)) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault)))));
    l06_joint_top__DOT__soc__DOT__accel_rdata = 0U;
    if (((((((((0U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                >> 2U))) | (2U == (0x3fU 
                                                   & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                      >> 2U)))) 
              | (3U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                 >> 2U)))) | (4U == 
                                              (0x3fU 
                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                  >> 2U)))) 
            | (5U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                               >> 2U)))) | (6U == (0x3fU 
                                                   & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                      >> 2U)))) 
          | (7U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                             >> 2U)))) | (8U == (0x3fU 
                                                 & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                    >> 2U))))) {
        l06_joint_top__DOT__soc__DOT__accel_rdata = 
            ((0U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                              >> 2U))) ? 0x42464131U
              : ((2U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                  >> 2U))) ? (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault) 
                                               << 3U) 
                                              | (((0U 
                                                   != vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code) 
                                                  << 2U) 
                                                 | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__finished) 
                                                     << 1U) 
                                                    | (0U 
                                                       != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))))
                  : ((3U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                      >> 2U))) ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code
                      : ((4U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                          >> 2U))) ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ticks
                          : ((5U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                              >> 2U)))
                              ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count
                              : ((6U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                  >> 2U)))
                                  ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines
                                  : ((7U == (0x3fU 
                                             & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                >> 2U)))
                                      ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines
                                      : 0x10U)))))));
    } else if ((9U == (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                >> 2U)))) {
        l06_joint_top__DOT__soc__DOT__accel_rdata = 0x800U;
    } else if (((0x10U <= (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                    >> 2U))) & (0x2aU 
                                                >= 
                                                (0x3fU 
                                                 & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                    >> 2U))))) {
        l06_joint_top__DOT__soc__DOT__accel_rdata = 
            ((0x1aU >= (0x1fU & ((0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                           >> 2U)) 
                                 - (IData)(0x10U))))
              ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
             [(0x1fU & ((0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                  >> 2U)) - (IData)(0x10U)))]
              : 0U);
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__accept));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_row_product 
        = (0xfffffU & VL_MULS_III(20, (0xfffffU & VL_EXTENDS_II(20,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__iy))), 
                                  (0xfffffU & VL_EXTENDS_II(20,9, 
                                                            (0xffU 
                                                             & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                             [9U])))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_address 
        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
           [3U] + (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_offset 
                   + ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob) 
                      + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))));
    l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed 
        = (((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U] 
                                        >> 0x1fU))))) 
            << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U])));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0U;
    if (vlSelfRef.resetn) {
        if (((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)) 
             & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__hit))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we 
                = (((~ ((IData)(0xfU) << (0xfU & VL_SHIFTL_III(4,32,32, 
                                                               (3U 
                                                                & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                                                   >> 2U)), 2U)))) 
                    & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we)) 
                   | (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ws) 
                                 << (0xfU & VL_SHIFTL_III(4,32,32, 
                                                          (3U 
                                                           & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                                              >> 2U)), 2U)))));
        }
        if ((((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)) 
              & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done)) 
             & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0xffffU;
        }
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rd 
        = (((QData)((IData)(((((((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                          >> 0x3cU)) 
                                 + ((IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                             >> 0x3cU)) 
                                    + (IData)((l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                               >> 0x3cU)))) 
                                << 0x1cU) | (0xf000000U 
                                             & (((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                          >> 0x38U)) 
                                                 + 
                                                 ((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                           >> 0x38U)) 
                                                  + (IData)(
                                                            (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                             >> 0x38U)))) 
                                                << 0x18U))) 
                              | ((0xf00000U & (((IData)(
                                                        (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                         >> 0x34U)) 
                                                + ((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                            >> 0x34U)) 
                                                   + (IData)(
                                                             (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                              >> 0x34U)))) 
                                               << 0x14U)) 
                                 | (0xf0000U & (((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                          >> 0x30U)) 
                                                 + 
                                                 ((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                           >> 0x30U)) 
                                                  + (IData)(
                                                            (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                             >> 0x30U)))) 
                                                << 0x10U)))) 
                             | (((0xf000U & (((IData)(
                                                      (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                       >> 0x2cU)) 
                                              + ((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                          >> 0x2cU)) 
                                                 + (IData)(
                                                           (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                            >> 0x2cU)))) 
                                             << 0xcU)) 
                                 | (0xf00U & (((IData)(
                                                       (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                        >> 0x28U)) 
                                               + ((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                           >> 0x28U)) 
                                                  + (IData)(
                                                            (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                             >> 0x28U)))) 
                                              << 8U))) 
                                | ((0xf0U & (((IData)(
                                                      (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                       >> 0x24U)) 
                                              + ((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                          >> 0x24U)) 
                                                 + (IData)(
                                                           (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                            >> 0x24U)))) 
                                             << 4U)) 
                                   | (0xfU & ((IData)(
                                                      (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                       >> 0x20U)) 
                                              + ((IData)(
                                                         (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                          >> 0x20U)) 
                                                 + (IData)(
                                                           (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                            >> 0x20U)))))))))) 
            << 0x20U) | (QData)((IData)(((((((IData)(
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                      >> 0x1cU)) 
                                             + ((IData)(
                                                        (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                         >> 0x1cU)) 
                                                + (IData)(
                                                          (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                           >> 0x1cU)))) 
                                            << 0x1cU) 
                                           | (0xf000000U 
                                              & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                           >> 0x18U)) 
                                                  + 
                                                  ((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                            >> 0x18U)) 
                                                   + (IData)(
                                                             (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                              >> 0x18U)))) 
                                                 << 0x18U))) 
                                          | ((0xf00000U 
                                              & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                           >> 0x14U)) 
                                                  + 
                                                  ((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                            >> 0x14U)) 
                                                   + (IData)(
                                                             (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                              >> 0x14U)))) 
                                                 << 0x14U)) 
                                             | (0xf0000U 
                                                & (((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                             >> 0x10U)) 
                                                    + 
                                                    ((IData)(
                                                             (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                              >> 0x10U)) 
                                                     + (IData)(
                                                               (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                >> 0x10U)))) 
                                                   << 0x10U)))) 
                                         | (((0xf000U 
                                              & (((IData)(
                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                           >> 0xcU)) 
                                                  + 
                                                  ((IData)(
                                                           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                            >> 0xcU)) 
                                                   + (IData)(
                                                             (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                              >> 0xcU)))) 
                                                 << 0xcU)) 
                                             | (0xf00U 
                                                & (((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                             >> 8U)) 
                                                    + 
                                                    ((IData)(
                                                             (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                              >> 8U)) 
                                                     + (IData)(
                                                               (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                >> 8U)))) 
                                                   << 8U))) 
                                            | ((0xf0U 
                                                & (((IData)(
                                                            (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                             >> 4U)) 
                                                    + 
                                                    ((IData)(
                                                             (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                              >> 4U)) 
                                                     + (IData)(
                                                               (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                >> 4U)))) 
                                                   << 4U)) 
                                               | (0xfU 
                                                  & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd) 
                                                     + 
                                                     ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx) 
                                                      + (IData)(l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2))))))))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rdx 
        = VL_SHIFTL_QQI(64,64,32, (((QData)((IData)(
                                                    (1U 
                                                     & (((0xfU 
                                                          & (IData)(
                                                                    (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                     >> 0x3cU))) 
                                                         + 
                                                         ((0xfU 
                                                           & (IData)(
                                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                      >> 0x3cU))) 
                                                          + 
                                                          (0xfU 
                                                           & (IData)(
                                                                     (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                      >> 0x3cU))))) 
                                                        >> 4U)))) 
                                    << 0x3fU) | (((QData)((IData)(
                                                                  (1U 
                                                                   & (((0xfU 
                                                                        & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x38U))) 
                                                                       + 
                                                                       ((0xfU 
                                                                         & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x38U))) 
                                                                        + 
                                                                        (0xfU 
                                                                         & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x38U))))) 
                                                                      >> 4U)))) 
                                                  << 0x3bU) 
                                                 | (((QData)((IData)(
                                                                     (1U 
                                                                      & (((0xfU 
                                                                           & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x34U))) 
                                                                          + 
                                                                          ((0xfU 
                                                                            & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x34U))) 
                                                                           + 
                                                                           (0xfU 
                                                                            & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x34U))))) 
                                                                         >> 4U)))) 
                                                     << 0x37U) 
                                                    | (((QData)((IData)(
                                                                        (1U 
                                                                         & (((0xfU 
                                                                              & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x30U))) 
                                                                             + 
                                                                             ((0xfU 
                                                                               & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x30U))) 
                                                                              + 
                                                                              (0xfU 
                                                                               & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x30U))))) 
                                                                            >> 4U)))) 
                                                        << 0x33U) 
                                                       | (((QData)((IData)(
                                                                           (1U 
                                                                            & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x2cU))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x2cU))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x2cU))))) 
                                                                               >> 4U)))) 
                                                           << 0x2fU) 
                                                          | (((QData)((IData)(
                                                                              (1U 
                                                                               & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x28U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x28U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x28U))))) 
                                                                                >> 4U)))) 
                                                              << 0x2bU) 
                                                             | (((QData)((IData)(
                                                                                (1U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x24U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x24U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x24U))))) 
                                                                                >> 4U)))) 
                                                                 << 0x27U) 
                                                                | (((QData)((IData)(
                                                                                (1U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x20U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x20U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x20U))))) 
                                                                                >> 4U)))) 
                                                                    << 0x23U) 
                                                                   | (QData)((IData)(
                                                                                ((0x80000000U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x1cU))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x1cU))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x1cU))))) 
                                                                                << 0x1bU)) 
                                                                                | ((0x8000000U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x18U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x18U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x18U))))) 
                                                                                << 0x17U)) 
                                                                                | ((0x800000U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x14U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x14U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x14U))))) 
                                                                                << 0x13U)) 
                                                                                | ((0x80000U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0x10U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0x10U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0x10U))))) 
                                                                                << 0xfU)) 
                                                                                | ((0x8000U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 0xcU))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 0xcU))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 0xcU))))) 
                                                                                << 0xbU)) 
                                                                                | ((0x800U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 8U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 8U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 8U))))) 
                                                                                << 7U)) 
                                                                                | ((0x80U 
                                                                                & (((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                                                                                >> 4U))) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(
                                                                                (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                                                                                >> 4U))) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(
                                                                                (l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
                                                                                >> 4U))))) 
                                                                                << 3U)) 
                                                                                | (8U 
                                                                                & (((0xfU 
                                                                                & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd)) 
                                                                                + 
                                                                                ((0xfU 
                                                                                & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx)) 
                                                                                + 
                                                                                (0xfU 
                                                                                & (IData)(l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2)))) 
                                                                                >> 1U))))))))))))))))))), 1U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__ready) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 = 0U;
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_beq) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq;
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bne) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = (1U & (~ (IData)(l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq)));
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bge) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = (1U & (~ (IData)(l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts)));
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bgeu) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = (1U & (~ (IData)(l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu)));
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slti_blt_slt) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts;
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sltiu_bltu_sltu) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 
            = l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out = 0U;
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal_jalr_addi_add_sub) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub)
                ? (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                   - vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2)
                : (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                   + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2));
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_compare) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0;
    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xori) 
                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xor))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
               ^ vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ori) 
                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_or))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
               | vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_andi) 
                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_and))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
               & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll) 
                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
               << (0x1fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2));
    } else if (((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl) 
                  | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli)) 
                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra)) 
                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out 
            = (IData)((0x1ffffffffULL & VL_SHIFTRS_QQI(33,33,5, 
                                                       (((QData)((IData)(
                                                                         (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra) 
                                                                           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai)) 
                                                                          & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                                                                             >> 0x1fU)))) 
                                                         << 0x20U) 
                                                        | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1))), 
                                                       (0x1fU 
                                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2))));
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold)) 
           & ((IData)(l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0) 
              & ((0x200001U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                >> 8U)) & (0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3 
        = ((IData)(l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0) 
           & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid)) 
              & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata = 
        ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready)
          ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata
          : ((0x8000U > vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
              ? vlSelfRef.l06_joint_top__DOT__soc__DOT__bram_q
              : ((0x20000000U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                  ? vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo
                 [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr))]
                  : ((0x20000004U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                      ? ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__overrun) 
                           << 3U) | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__framing) 
                                     << 2U)) | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_ready) 
                                                 << 1U) 
                                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__rx_valid)))
                      : ((0x20000008U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                          ? (1U | ((IData)(vlSelfRef.fault) 
                                   << 1U)) : ((0x2000000cU 
                                               == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                                               ? vlSelfRef.progress
                                               : ((0x20000010U 
                                                   == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                                                   ? 
                                                  (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault) 
                                                    << 2U) 
                                                   | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_finished) 
                                                       << 1U) 
                                                      | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy)))
                                                   : 
                                                  ((0x100001U 
                                                    == 
                                                    (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                     >> 9U))
                                                    ? 
                                                   ((0x100U 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)
                                                     ? 
                                                    ((0U 
                                                      == 
                                                      (0xffU 
                                                       & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                      ? (IData)(vlSelfRef.flash_csn)
                                                      : 
                                                     ((4U 
                                                       == 
                                                       (0xffU 
                                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                       ? (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__received)
                                                       : 
                                                      ((8U 
                                                        == 
                                                        (0xffU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                        ? 
                                                       (((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__done) 
                                                         << 1U) 
                                                        | (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__busy))
                                                        : 0U)))
                                                     : 
                                                    ((0U 
                                                      == 
                                                      (0xffU 
                                                       & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                      ? 
                                                     ((((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled) 
                                                        << 4U) 
                                                       | (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__have_frame) 
                                                           << 3U) 
                                                          | ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__tx_ready) 
                                                             << 2U))) 
                                                      | (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__link_error) 
                                                          << 1U) 
                                                         | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pending)))
                                                      : 
                                                     ((4U 
                                                       == 
                                                       (0xffU 
                                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                       ? vlSelfRef.l06_joint_top__DOT__link__DOT__frame_id
                                                       : 
                                                      ((8U 
                                                        == 
                                                        (0xffU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                        ? vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_crc
                                                        : 
                                                       ((0xcU 
                                                         == 
                                                         (0xffU 
                                                          & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                         ? 
                                                        (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count) 
                                                          << 0x10U) 
                                                         | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__good_count))
                                                         : 
                                                        ((0x10U 
                                                          == 
                                                          (0xffU 
                                                           & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                          ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index)
                                                          : 
                                                         ((0x14U 
                                                           == 
                                                           (0xffU 
                                                            & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))
                                                           ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_data)
                                                           : 0U)))))))
                                                    : 
                                                   ((0x200001U 
                                                     == 
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                      >> 8U))
                                                     ? l06_joint_top__DOT__soc__DOT__accel_rdata
                                                     : 0U)))))))));
    if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata;
    } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        if ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)) {
            if ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata 
                       >> 0x10U);
            }
        } else {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
                = (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata);
        }
    } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
            = ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                ? ((1U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                    ? (vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata 
                       >> 0x18U) : (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata 
                                             >> 0x10U)))
                : ((1U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                    ? (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata 
                                >> 8U)) : (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata)));
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias_bound 
        = ((VL_GTS_IQQ(64, 0ULL, l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed)
             ? (- l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed)
             : l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed) 
           + VL_SHIFTL_QQI(64,64,32, (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)), 0xeU));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done 
        = ((IData)(vlSelfRef.resetn) & (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) 
                                         & ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                                            & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                                               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata) 
                                                  | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata))))) 
                                        | ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                                           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst))));
    vlSelfRef.cnn_start = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we) 
                           & (IData)(((4U == (0xfcU 
                                              & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) 
                                      & (1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata))));
    l06_joint_top__DOT__ev = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3) 
                              & (0x100001U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                               >> 9U)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer)
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata
            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q);
    vlSelfRef.l06_joint_top__DOT____Vcellinp__spi__select 
        = ((IData)(l06_joint_top__DOT__ev) & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                              >> 8U));
    vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select 
        = ((~ (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
               >> 8U)) & (IData)(l06_joint_top__DOT__ev));
    vlSelfRef.l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0 
        = ((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
           & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)));
    vlSelfRef.l06_joint_top__DOT__link__DOT__tx_write 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0) 
           & (0x1cU == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)));
}

VL_ATTR_COLD void Vl06_joint_top___024root___eval_triggers__stl(Vl06_joint_top___024root* vlSelf);

VL_ATTR_COLD bool Vl06_joint_top___024root___eval_phase__stl(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_phase__stl\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VstlExecute;
    // Body
    Vl06_joint_top___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = vlSelfRef.__VstlTriggered.any();
    if (__VstlExecute) {
        Vl06_joint_top___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__ico(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___dump_triggers__ico\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VicoTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VicoTriggered.word(0U))) {
        VL_DBG_MSGF("         'ico' region trigger index 0 is active: Internal 'ico' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__act(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___dump_triggers__act\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VactTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @(posedge clk)\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vl06_joint_top___024root___dump_triggers__nba(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___dump_triggers__nba\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VnbaTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @(posedge clk)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vl06_joint_top___024root___ctor_var_reset(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___ctor_var_reset\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->name());
    vlSelf->clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16707436170211756652ull);
    vlSelf->resetn = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8624841754543469506ull);
    vlSelf->uart_rx = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2399467654730215438ull);
    vlSelf->link_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 8860240456920346702ull);
    vlSelf->link_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5837540339062075437ull);
    vlSelf->miso = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4240847957141628474ull);
    vlSelf->uart_tx = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1761512799854230840ull);
    vlSelf->link_ack = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3574660794941682616ull);
    vlSelf->link_return = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2226561021401405488ull);
    vlSelf->flash_csn = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2002936110207810266ull);
    vlSelf->flash_sclk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13130400928625086448ull);
    vlSelf->flash_mosi = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8777728623982306914ull);
    vlSelf->line_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10585016306379042979ull);
    vlSelf->line_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15928304189103491516ull);
    vlSelf->line_addr = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 8099405354328795812ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->line_wdata, __VscopeHash, 1369757930970422314ull);
    vlSelf->line_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10024360177821275750ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->line_rdata, __VscopeHash, 15110567000851201610ull);
    vlSelf->trap = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18214934560881419504ull);
    vlSelf->fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1992564187912778249ull);
    vlSelf->progress = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2606968070563904615ull);
    vlSelf->pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4211327832146562899ull);
    vlSelf->a0 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17342812819118991936ull);
    vlSelf->cnn_start = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13991700831594828639ull);
    vlSelf->receive_enabled = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15396319528287632875ull);
    vlSelf->l06_joint_top__DOT____Vcellinp__link__select = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14396061330959175601ull);
    vlSelf->l06_joint_top__DOT____Vcellinp__spi__select = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 120318394419006968ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__local_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2983590378227883498ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__local_hold = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9544515887780690750ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__address_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9361829589883579542ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6493445333684197804ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__addr = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 18211469853858599327ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12430143735552676796ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__wstrb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 14504734223921463067ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 655190144018799480ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__rdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13072828247261548121ull);
    for (int __Vi0 = 0; __Vi0 < 8192; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__bram[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2007817191702940706ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10477961508240548323ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14692855599982782894ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3788623046092889478ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_rdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14880589765673631568ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18278093890796139489ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2879956193435480172ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7952104519334908496ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache_addr = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 1899003401898808404ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__cache_data, __VscopeHash, 17258568764751093452ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__maint_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15728467865352735346ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__maint_finished = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6626199468055840684ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__maint_busy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12314471483963051736ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__maint_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8168527815201692741ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_busy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8135840460577080439ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12073586610847345785ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6160997573826389612ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11545896043882449296ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16490437685350469425ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_addr = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 16180597201985069131ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel_data, __VscopeHash, 290679716755199648ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel_we = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2887614730085315860ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__bram_q = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14788189287594026224ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__rx_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6806704329785206689ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__tx_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11132418394191396885ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__framing = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3697921713949450183ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__overrun = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4531145013507502366ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__pop = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5872015615911971086ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__push = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7401554742459021755ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__clear_uart = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 98439150865758267ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__tx_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15184279852674736884ull);
    vlSelf->l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10028547939593711023ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3335714204740801346ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9877213793718590059ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 744390759343689280ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 7216239736996865262ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10601580374400410575ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3542337837525174969ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 6697129266756232031ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 5593782873204664202ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5110551575503146549ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6650304898717693786ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14855214990982942749ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17108926614524150495ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12186192356002914216ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 1915325155945463922ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__next_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 928525707464746744ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__timer = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10404303209057365916ull);
    for (int __Vi0 = 0; __Vi0 < 32; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13536037684815307505ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11034835252406494536ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_rd = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6014102678164621845ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wait = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9274727057906760984ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17328868179922708864ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12678786856756463915ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_rd = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15923046612653238938ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9593948630308608643ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 428668828947390774ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10048659058268877172ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6546909349335897852ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17114527310008102996ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 6087879126480751192ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 14974710900856573891ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11095184281968329767ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3907461401625535669ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7035320396056053302ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5566814101836988770ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12806368686427318292ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10961092359160386402ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6124375325770739077ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14033101297905356982ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1065144618240211894ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13729472885351458321ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11551942218788237110ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13980220426903124599ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10057221309178098130ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_beq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7697671870545198404ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bne = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8355899079888305014ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_blt = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3283311192945244522ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bge = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15196032193453338702ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bltu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1794422612039303778ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bgeu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3020865723512151757ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lb = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7229947280958668736ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6463918350057588862ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12891441564901372833ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lbu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12596615404939952518ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lhu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12537946293910439528ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sb = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2435407328562092531ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13299938406010220174ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5413711853821347628ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_addi = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7808403031486781062ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7021124238377313512ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7857226883026357543ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xori = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6887081754528805351ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ori = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2095791298858853466ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_andi = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4872693884738028427ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 929345822929517940ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7370618010646606150ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17321359545097143122ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_add = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8882506163602692854ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1797928504857880870ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16601313687730607023ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 83011403756096981ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12654576227950185124ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xor = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7929548432256504495ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1808171581276856909ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4244518403276861907ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_or = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7192774985839817431ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_and = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7292924569139049402ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18096893380541683547ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12178408421788960352ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7375025439720401302ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17325742558537661141ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ecall_ebreak = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16978467780106579614ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_fence = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1412614179208322328ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_getq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7115374913151810955ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_setq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8698165218056482463ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_maskirq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11059687085945441580ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_waitirq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2795906342029700501ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_timer = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10615016210298813503ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8378396087115122738ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 9013001316348913805ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1 = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 7789474530930734623ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2 = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 11361234942031108229ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 9704802948722700854ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7726238770894208099ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17978097792626918287ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3624875836873005530ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10633414374255330867ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13114804632772355584ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13734549606392431702ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slli_srli_srai = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1804268631742211627ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_jalr_addi_slti_sltiu_xori_ori_andi = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6367070333633718786ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3327371501552878917ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal_jalr_addi_add_sub = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15619239580625553411ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slti_blt_slt = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1940550174766508769ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sltiu_bltu_sltu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5654832362107461128ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7572197316789449685ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lbu_lhu_lw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11815664506379759716ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9161658383279502240ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10949949714236208504ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_compare = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17896535600140788237ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__is_rdcycle_rdcycleh_rdinstr_rdinstrh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2738178940435249972ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4864175089496641468ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8197642428003499304ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7960275903529988744ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4166714342437490632ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_compr = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6286115958873838432ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6962333108682808727ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7148878055850044628ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2588875421226301036ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 9365325788224601365ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10287064427696160800ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 15791741739055246764ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5245143885476721ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__do_waitirq = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4320186932325102432ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17427741221925241397ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_q = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14544135502387127768ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12728795831918534595ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18329728100536851346ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2713157423297043774ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12986849673854532385ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1536916683828248883ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mul = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14542240724794688348ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5905815398361775271ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2390836206774355616ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4090825515178733049ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1992079469951518980ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__pcpi_wait_q = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 615284925698801232ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 1709150987360758621ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 7473273722658557967ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 10285919198691448637ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 15758149456975880054ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs1 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 3459835178207479077ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs2 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 15085081084198798373ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rd = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 47895161788996452ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rdx = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 9100855635867845919ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter = VL_SCOPED_RAND_RESET_I(7, __VscopeHash, 8444303997967407489ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_waiting = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10083222310175833200ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_finish = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7679196345079723799ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12685126853225972576ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16039744570004991493ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4753875395503012123ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8490860728272883769ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__pcpi_wait_q = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2249691334788446935ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__start = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18113836298691191541ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3495006178229589569ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor = VL_SCOPED_RAND_RESET_Q(63, __VscopeHash, 9397392961235873603ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5307956823597978426ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7178224837039902261ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2032178109420436426ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__outsign = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10303153907221499611ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__state = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 6352377607070115666ull);
    for (int __Vi0 = 0; __Vi0 < 27; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13583010779759223299ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__fatal = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7336473325356109974ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__finished = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5456622107257309786ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11600904845899567ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ticks = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16599338203096093628ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11485706249539468664ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ob = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 5833405216222920933ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ci = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 1750824859518148284ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__lane = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 13428148422560724691ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 4492753654983372710ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wi = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 11830342071189000433ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ki = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 4522876056871088102ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ky = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 14179163484323439993ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kx = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 12137057591510581703ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__y = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 1921722315101346953ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__x = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 1580375450680228388ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__idx = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17567932110828909953ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kterms = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4853951384047403546ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6049901098645261647ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 3370975394736576621ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3325341068872183395ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 7122184071367883916ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line, __VscopeHash, 5651594145919325726ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 3715156106977552161ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, __VscopeHash, 18300435621741557443ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__va, __VscopeHash, 2349014223061724769ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__vb, __VscopeHash, 17402035109643173776ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__vo, __VscopeHash, 15707607775902695330ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__read_tag = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 3889304285685613947ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3729321468626297543ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__issued = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 16461248364171626528ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__collected = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 16139931920117341875ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__vcount = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 4795995437399634706ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__phase = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 16929322565623684849ull);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__first[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7894304803404443665ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_address = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12228647263495768270ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1322388843002509719ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__conv_vector = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3864130825258298272ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__elem_vector = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3369360932456233105ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4802744246472762110ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__fast_mac = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1956149368453174903ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__low_line, __VscopeHash, 12845122983799272969ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__inputs, __VscopeHash, 696248899777392251ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__scalar = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6275843108434002718ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__add_first = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11947217767091716885ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 10205742958909518490ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 7032809496334917133ull);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__bias[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12795759216454617207ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mult[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17282912136382313229ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[__Vi0] = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 9001930090115615349ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__acc[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4170321184688046489ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product[__Vi0] = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 2075690059098847663ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__iy = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 4661912304835021429ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__ix = VL_SCOPED_RAND_RESET_I(11, __VscopeHash, 15562028721533977711ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_pixel = VL_SCOPED_RAND_RESET_I(20, __VscopeHash, 9731285088992476337ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_row_product = VL_SCOPED_RAND_RESET_I(20, __VscopeHash, 1087984254200471209ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_byte_offset = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11367529845930224373ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__output_offset = VL_SCOPED_RAND_RESET_I(27, __VscopeHash, 3609969205542052778ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__output_address = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13075002094405930925ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__weight_offset = VL_SCOPED_RAND_RESET_I(24, __VscopeHash, 12664979064662007325ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 7920616738907688913ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 4697477556394562275ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 15892591636747353031ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__elements = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13416123903510620871ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 621547111513900582ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16350150756056360074ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane_product = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 3143869235754994085ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane_product = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 4333726168101698678ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane_product = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 5864567555024343671ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements_product = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 2047362094751092751ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__output_elements_product = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 2353405650529924129ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms_product = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 1330048368044884737ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__weight_bytes = VL_SCOPED_RAND_RESET_I(27, __VscopeHash, 14116820203203822807ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14521976783429141620ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 8826937276236237677ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 4982482459075854362ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_byte = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3750129743612295770ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector, __VscopeHash, 3620734722710762657ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_mask = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 6825616924453113603ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5066270094267935483ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11472958961522040997ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, __VscopeHash, 14762730520040791443ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7996272488406045979ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1056641807092248340ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7613027400336280321ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14776654926437181687ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qmult = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11798329901795574126ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qshift = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 17167794445488316970ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qdone = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6239577840923690789ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__qresult = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8922646838484783585ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__bias_bound = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 7951277185971878072ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__add_sum = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 943803814922958169ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 16141939681688184245ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 11839519893588053025ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 13450337556557055887ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 7544568483298296886ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15773691824557499152ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 9475274820334697611ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6285255094442547582ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 10885374396249199845ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 14747804220809905860ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6639138165669787006ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 10615278180210947783ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3232125525417548594ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3745155952937714820ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 16598664684404879148ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 17325846019468919193ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 14966606960368353057ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 13039269847029557103ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 11480154223454662203ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 1216281160166524526ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 964487839655444192ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 10210501958538031175ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 17456692211607741572ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 16561035612276616133ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15629675711468223056ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 1301201542358323879ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15405201260762549142ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 531564350075894922ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15784431929496708885ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 18098212475886067985ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 2819435327507405749ull);
    for (int __Vi0 = 0; __Vi0 < 2048; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 13465174662356135758ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__wq = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3833293592885732789ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT____Vlvbound_h4c58702b__0 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11681759411953249822ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4, __VscopeHash, 1229230475090639835ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 5926397397061368184ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 3956114679175863910ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 5690415898070624248ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 12305256764197681179ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd, __VscopeHash, 10416060997134922908ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 16941875245070888779ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8871109052350634221ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12468628295081740573ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rt = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 15973008933294692891ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt = VL_SCOPED_RAND_RESET_I(22, __VscopeHash, 1184108621161915329ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb, __VscopeHash, 8804768458133221521ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb, __VscopeHash, 3459652855675923846ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16548574318692251042ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4401776350491676048ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 6110852225735503470ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 4472149342380004356ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3536394682629939597ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 9183297615007028750ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__restored = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16089457645020096175ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned, __VscopeHash, 15578426993136436913ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10134872423705843137ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8876412844570093236ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3259852676232022582ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7967318749468478372ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15894177096730423544ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14513433021537496928ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10308124692172392610ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10819228771370275077ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 11636243592178898551ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 10721856362660520785ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd, __VscopeHash, 16025005723646748161ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad, __VscopeHash, 4653931852139670364ull);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__d0[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15304214497446463117ull);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__d1[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8552973770210765218ull);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__d2[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11027586095081236370ull);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__d3[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17124882657759263283ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__q0 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2022721969635897528ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__q1 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13538417746116882085ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__q2 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11837098404146044705ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__q3 = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11675833444638577406ull);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__tag[__Vi0] = VL_SCOPED_RAND_RESET_I(14, __VscopeHash, 16938483984919743254ull);
    }
    VL_SCOPED_RAND_RESET_W(256, vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__live, __VscopeHash, 6197925264141768678ull);
    VL_SCOPED_RAND_RESET_W(256, vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__dirty, __VscopeHash, 15609057888418480165ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__mi = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 11213665046889947107ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__state = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 16136884841248352664ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__saved = VL_SCOPED_RAND_RESET_I(26, __VscopeHash, 5963779092770922608ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__wd = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1363572075033880907ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__ws = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 7581926349695931907ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__timer = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16805827060847088416ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__si = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15490893479310352597ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__ri = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15439264702994185442ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__hit = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 968166073075113988ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 3318938461021792972ull);
    VL_SCOPED_RAND_RESET_W(128, vlSelf->l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in, __VscopeHash, 7968599582717857734ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rx1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11906578715501188018ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rx2 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13736590564829515743ull);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15212177758132296704ull);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 7077681449689431268ull);
    }
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rw = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 352793912263471633ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rr = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 11899923997645250008ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tw = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 7282899400622941769ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tr = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 2331271548937195792ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rx_count = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 13722159966074779348ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rc = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 10352549895543263767ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tc = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 16013648020679708536ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 1149071767531727967ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 5702664215783072426ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rshift = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 5572591460734653112ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tshift = VL_SCOPED_RAND_RESET_I(10, __VscopeHash, 9897582595683221700ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3023393358521746270ull);
    vlSelf->l06_joint_top__DOT__soc__DOT__uart__DOT__tbusy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11172413392412714409ull);
    vlSelf->l06_joint_top__DOT__link__DOT__pending = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18222280712987229804ull);
    vlSelf->l06_joint_top__DOT__link__DOT__link_error = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11258475141726033590ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 8454356299516460897ull);
    vlSelf->l06_joint_top__DOT__link__DOT__pixel_data = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3230460711876559955ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14109075716917894661ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7388157720945981604ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16079659607384483694ull);
    vlSelf->l06_joint_top__DOT__link__DOT__have_frame = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1643850935794289125ull);
    vlSelf->l06_joint_top__DOT__link__DOT__bad_pulse = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1700206510718712124ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_id = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14322482823193290999ull);
    vlSelf->l06_joint_top__DOT__link__DOT__pixel_crc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10022911436529256144ull);
    vlSelf->l06_joint_top__DOT__link__DOT__good_count = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 13741986635556735274ull);
    vlSelf->l06_joint_top__DOT__link__DOT__bad_count = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 12070926879682269864ull);
    vlSelf->l06_joint_top__DOT__link__DOT__pixel_index = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 962244829656868741ull);
    vlSelf->l06_joint_top__DOT__link__DOT__receive_enabled = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 958581016855429264ull);
    vlSelf->l06_joint_top__DOT__link__DOT__accept = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2884280515202549847ull);
    vlSelf->l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_fault = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2647127506748280627ull);
    vlSelf->l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_valid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 415835695348471489ull);
    vlSelf->l06_joint_top__DOT__link__DOT__tx_ready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12938664317388763043ull);
    vlSelf->l06_joint_top__DOT__link__DOT__tx_overrun = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10939185735695575042ull);
    vlSelf->l06_joint_top__DOT__link__DOT__tx_write = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12355788486889256702ull);
    vlSelf->l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11403127788105376652ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 11586270161803409593ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_meta = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15377360156895415624ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_sync = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11557185623653771914ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_meta = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 13086301422121699524ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_sync = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 9710999763892622746ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11217786632736589374ull);
    vlSelf->l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 8797450240261556359ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 11533921134859583486ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 16459226911180694590ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 1389929962209101339ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 14714081145727959603ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 15764538053992362148ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15992392239966799510ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1858290430385675621ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16221648930865062368ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17343932850982289315ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 10964774855223374866ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 7540831895969633089ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 7337640956229959005ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 16643388510338094920ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6575494711723391259ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received = VL_SCOPED_RAND_RESET_I(17, __VscopeHash, 17116832041888692800ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9145518380520757494ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16166409137897873632ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7616670791215339536ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17926044539987488598ull);
    for (int __Vi0 = 0; __Vi0 < 43200; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6886161730471130404ull);
    }
    for (int __Vi0 = 0; __Vi0 < 43200; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 11045248185380450330ull);
    }
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 12599867186342982263ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 18125796707274546006ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_byte_ok = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7947301403153789695ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_block_header = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 17290792930778325896ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_frame_crc = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 9258696494215598847ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h02227dc0__0 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4296589089381434915ull);
    vlSelf->l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h7b445deb__0 = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 5515010044065384482ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rx1 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12321422874231555143ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10889850332151354060ull);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo[__Vi0] = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4569783030401564398ull);
    }
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rw = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 15114055381840580042ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rr = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 6585359527817748475ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tw = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 5951527578033419226ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tr = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 897838994536365168ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rx_count = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 8030769954182320748ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rc = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 2589766974841787192ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tc = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 9301229361590784336ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 447305244851947405ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tb = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 10841748205907169113ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 16993385007258503805ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift = VL_SCOPED_RAND_RESET_I(10, __VscopeHash, 14266532784263250846ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1133952672716379903ull);
    vlSelf->l06_joint_top__DOT__link__DOT__return_uart__DOT__tbusy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10803675843726460588ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__busy = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9294594772747227262ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__done = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16484385991307618652ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__tx_shift = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3980599813373535722ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__rx_shift = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3777860140718242690ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__received = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 4664970440175684465ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__bit_index = VL_SCOPED_RAND_RESET_I(3, __VscopeHash, 18269553885660401721ull);
    vlSelf->l06_joint_top__DOT__spi__DOT__divider = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 9441678477308079884ull);
    vlSelf->__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__Vfuncout = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 18397065285549226022ull);
    vlSelf->__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_header__26__index = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 9698438612979899151ull);
    vlSelf->__Vtrigprevexpr___TOP__clk__0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9526919608049418986ull);
}
