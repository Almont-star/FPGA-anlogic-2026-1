// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vl06_joint_top.h for the primary calling header

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top___024root.h"

void Vl06_joint_top___024root___ico_sequent__TOP__0(Vl06_joint_top___024root* vlSelf);

void Vl06_joint_top___024root___eval_ico(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_ico\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VicoTriggered.word(0U))) {
        Vl06_joint_top___024root___ico_sequent__TOP__0(vlSelf);
    }
}

VL_INLINE_OPT void Vl06_joint_top___024root___ico_sequent__TOP__0(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___ico_sequent__TOP__0\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ l06_joint_top__DOT__ev;
    l06_joint_top__DOT__ev = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0;
    l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 = 0;
    // Body
    if (vlSelfRef.resetn) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write 
            = ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
               & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read 
            = ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
               & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                  | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch) 
                     | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done 
            = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) 
                & ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                   & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                      | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata) 
                         | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata))))) 
               | ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                  & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0U;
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
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0xffffU;
        }
        l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__valid;
    } else {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0U;
        l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 = 0U;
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
    vlSelfRef.cnn_start = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we) 
                           & (IData)(((4U == (0xfcU 
                                              & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) 
                                      & (1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata))));
    l06_joint_top__DOT__ev = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3) 
                              & (0x100001U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                               >> 9U)));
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

void Vl06_joint_top___024root___eval_triggers__ico(Vl06_joint_top___024root* vlSelf);

bool Vl06_joint_top___024root___eval_phase__ico(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_phase__ico\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VicoExecute;
    // Body
    Vl06_joint_top___024root___eval_triggers__ico(vlSelf);
    __VicoExecute = vlSelfRef.__VicoTriggered.any();
    if (__VicoExecute) {
        Vl06_joint_top___024root___eval_ico(vlSelf);
    }
    return (__VicoExecute);
}

void Vl06_joint_top___024root___eval_act(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_act\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

void Vl06_joint_top___024root___nba_sequent__TOP__0(Vl06_joint_top___024root* vlSelf);

void Vl06_joint_top___024root___eval_nba(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___eval_nba\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        Vl06_joint_top___024root___nba_sequent__TOP__0(vlSelf);
    }
}

extern const VlWide<8>/*255:0*/ Vl06_joint_top__ConstPool__CONST_h9e67c271_0;

VL_INLINE_OPT void Vl06_joint_top___024root___nba_sequent__TOP__0(Vl06_joint_top___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vl06_joint_top___024root___nba_sequent__TOP__0\n"); );
    Vl06_joint_top__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ l06_joint_top__DOT__ev;
    l06_joint_top__DOT__ev = 0;
    IData/*31:0*/ l06_joint_top__DOT__soc__DOT__accel_rdata;
    l06_joint_top__DOT__soc__DOT__accel_rdata = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0;
    l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rinst;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rinst = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rdata;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rdata = 0;
    CData/*0:0*/ l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_wdata;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_wdata = 0;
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
    VlUnpacked<CData/*7:0*/, 16> l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo;
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo[__Vi0] = 0;
    }
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__a;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__a = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__an;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__an = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__b;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__b = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__bn;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__bn = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__base;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__base = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__length;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__length = 0;
    CData/*0:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__a;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__a = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__an;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__an = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__b;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__b = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__bn;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__bn = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__Vfuncout = 0;
    QData/*63:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__Vfuncout = 0;
    QData/*63:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__Vfuncout = 0;
    QData/*63:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__Vfuncout;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__Vfuncout = 0;
    QData/*63:0*/ __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v;
    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__Vfuncout;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__crc;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__crc = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__value;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__value = 0;
    SData/*15:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__Vfuncout;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__Vfuncout = 0;
    SData/*15:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__crc;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__crc = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__value;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__value = 0;
    SData/*15:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__Vfuncout;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__Vfuncout = 0;
    SData/*15:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__crc;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__crc = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__value;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__value = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__Vfuncout;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__crc;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__crc = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__value;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__value = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__Vfuncout;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__crc;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__crc = 0;
    CData/*7:0*/ __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__value;
    __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__value = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__maint_req;
    __Vdly__l06_joint_top__DOT__soc__DOT__maint_req = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out = 0;
    QData/*63:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc = 0;
    QData/*63:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0;
    CData/*3:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter = 0;
    CData/*6:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend = 0;
    QData/*62:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count = 0;
    SData/*10:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0;
    SData/*10:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0;
    CData/*5:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line);
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel = 0;
    SData/*10:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki = 0;
    CData/*2:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky = 0;
    CData/*2:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx = 0;
    SData/*10:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache);
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line);
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va);
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb);
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo);
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode = 0;
    IData/*25:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd);
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm = 0;
    CData/*2:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result);
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = 0;
    QData/*63:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0 = 0;
    CData/*5:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache_done = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__accel_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel_done = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw = 0;
    IData/*25:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd);
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw = 0;
    IData/*25:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa = 0;
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad);
    VlWide<4>/*127:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned;
    VL_ZERO_W(128, __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned);
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi = 0;
    CData/*3:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0;
    IData/*25:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved = 0;
    CData/*3:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer = 0;
    VlWide<8>/*255:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty;
    VL_ZERO_W(256, __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty);
    VlWide<8>/*255:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live;
    VL_ZERO_W(256, __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live);
    CData/*3:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw = 0;
    SData/*9:0*/ __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__link__DOT__byte_valid;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__link__DOT__bad_count;
    __Vdly__l06_joint_top__DOT__link__DOT__bad_count = 0;
    CData/*2:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0;
    CData/*5:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc = 0;
    IData/*31:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc = 0;
    IData/*16:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high = 0;
    CData/*1:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok = 0;
    CData/*3:0*/ __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift = 0;
    CData/*4:0*/ __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw = 0;
    SData/*9:0*/ __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift;
    __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift = 0;
    CData/*7:0*/ __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift;
    __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift = 0;
    CData/*2:0*/ __Vdly__l06_joint_top__DOT__spi__DOT__bit_index;
    __Vdly__l06_joint_top__DOT__spi__DOT__bit_index = 0;
    SData/*15:0*/ __Vdly__l06_joint_top__DOT__spi__DOT__divider;
    __Vdly__l06_joint_top__DOT__spi__DOT__divider = 0;
    CData/*0:0*/ __Vdly__flash_sclk;
    __Vdly__flash_sclk = 0;
    CData/*0:0*/ __Vdly__l06_joint_top__DOT__spi__DOT__busy;
    __Vdly__l06_joint_top__DOT__spi__DOT__busy = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v0 = 0;
    SData/*12:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v1 = 0;
    SData/*12:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v1;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v2 = 0;
    SData/*12:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v2;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v2 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v2;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v2 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v3 = 0;
    SData/*12:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v3;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v3 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v3;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v3 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 = 0;
    CData/*4:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 = 0;
    SData/*10:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 = 0;
    CData/*5:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v2 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v3 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v4;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v4 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v5;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v5 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v6;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v6 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v7;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v7 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v8;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v8 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v9;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v9 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v10;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v10 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v11;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v11 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v12;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v12 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v13;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v13 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v14;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v14 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v15;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v15 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 = 0;
    IData/*31:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 = 0;
    CData/*4:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 = 0;
    SData/*13:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 = 0;
    CData/*7:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0;
    __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0;
    __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0;
    __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 = 0;
    SData/*15:0*/ __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0;
    __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0;
    __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0;
    __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 = 0;
    SData/*15:0*/ __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0;
    __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0;
    __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0;
    __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0;
    __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0;
    __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 = 0;
    CData/*7:0*/ __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0;
    __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 = 0;
    CData/*3:0*/ __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0;
    __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 = 0;
    CData/*0:0*/ __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0;
    __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 = 0;
    VlWide<4>/*127:0*/ __Vtemp_3;
    VlWide<4>/*127:0*/ __Vtemp_4;
    VlWide<4>/*127:0*/ __Vtemp_5;
    VlWide<4>/*127:0*/ __Vtemp_6;
    VlWide<4>/*127:0*/ __Vtemp_7;
    VlWide<4>/*127:0*/ __Vtemp_8;
    VlWide<4>/*127:0*/ __Vtemp_9;
    VlWide<4>/*127:0*/ __Vtemp_10;
    VlWide<4>/*127:0*/ __Vtemp_11;
    VlWide<4>/*127:0*/ __Vtemp_12;
    VlWide<4>/*127:0*/ __Vtemp_13;
    VlWide<4>/*127:0*/ __Vtemp_14;
    VlWide<4>/*127:0*/ __Vtemp_15;
    VlWide<4>/*127:0*/ __Vtemp_16;
    VlWide<4>/*127:0*/ __Vtemp_17;
    VlWide<4>/*127:0*/ __Vtemp_18;
    VlWide<4>/*127:0*/ __Vtemp_19;
    VlWide<4>/*127:0*/ __Vtemp_20;
    VlWide<4>/*127:0*/ __Vtemp_21;
    VlWide<4>/*127:0*/ __Vtemp_22;
    VlWide<4>/*127:0*/ __Vtemp_23;
    VlWide<4>/*127:0*/ __Vtemp_24;
    VlWide<4>/*127:0*/ __Vtemp_25;
    VlWide<4>/*127:0*/ __Vtemp_26;
    VlWide<4>/*127:0*/ __Vtemp_27;
    VlWide<4>/*127:0*/ __Vtemp_28;
    VlWide<4>/*127:0*/ __Vtemp_29;
    VlWide<4>/*127:0*/ __Vtemp_30;
    VlWide<4>/*127:0*/ __Vtemp_31;
    VlWide<4>/*127:0*/ __Vtemp_32;
    VlWide<4>/*127:0*/ __Vtemp_33;
    VlWide<4>/*127:0*/ __Vtemp_34;
    VlWide<4>/*127:0*/ __Vtemp_35;
    VlWide<8>/*255:0*/ __Vtemp_36;
    VlWide<8>/*255:0*/ __Vtemp_37;
    VlWide<4>/*127:0*/ __Vtemp_38;
    VlWide<4>/*127:0*/ __Vtemp_39;
    VlWide<4>/*127:0*/ __Vtemp_40;
    VlWide<4>/*127:0*/ __Vtemp_41;
    VlWide<4>/*127:0*/ __Vtemp_42;
    VlWide<4>/*127:0*/ __Vtemp_43;
    VlWide<4>/*127:0*/ __Vtemp_44;
    VlWide<4>/*127:0*/ __Vtemp_45;
    VlWide<4>/*127:0*/ __Vtemp_46;
    VlWide<4>/*127:0*/ __Vtemp_47;
    VlWide<4>/*127:0*/ __Vtemp_48;
    VlWide<4>/*127:0*/ __Vtemp_49;
    VlWide<4>/*127:0*/ __Vtemp_50;
    VlWide<4>/*127:0*/ __Vtemp_51;
    VlWide<4>/*127:0*/ __Vtemp_52;
    VlWide<4>/*127:0*/ __Vtemp_53;
    VlWide<3>/*95:0*/ __Vtemp_56;
    VlWide<3>/*95:0*/ __Vtemp_57;
    VlWide<3>/*95:0*/ __Vtemp_58;
    VlWide<3>/*95:0*/ __Vtemp_61;
    VlWide<3>/*95:0*/ __Vtemp_62;
    VlWide<3>/*95:0*/ __Vtemp_63;
    VlWide<3>/*95:0*/ __Vtemp_64;
    // Body
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer;
    __Vdly__l06_joint_top__DOT__link__DOT__byte_valid 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid;
    __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 = 0U;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length;
    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index;
    __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1;
    __VdlySet__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift;
    __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 = 0U;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb;
    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift 
        = vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift;
    __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U];
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v1 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ky;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ticks;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v0 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v1 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v2 = 0U;
    __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v3 = 0U;
    __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift 
        = vlSelfRef.l06_joint_top__DOT__spi__DOT__rx_shift;
    __Vdly__l06_joint_top__DOT__spi__DOT__bit_index 
        = vlSelfRef.l06_joint_top__DOT__spi__DOT__bit_index;
    __Vdly__l06_joint_top__DOT__spi__DOT__divider = vlSelfRef.l06_joint_top__DOT__spi__DOT__divider;
    __Vdly__flash_sclk = vlSelfRef.flash_sclk;
    __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift 
        = vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift;
    __Vdly__l06_joint_top__DOT__spi__DOT__busy = vlSelfRef.l06_joint_top__DOT__spi__DOT__busy;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__timer;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[4U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[4U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[5U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[5U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[6U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[6U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[7U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[7U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ws;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[4U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[4U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[5U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[5U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[6U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[6U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[7U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[7U];
    __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product;
    __Vdly__l06_joint_top__DOT__soc__DOT__maint_req 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_req;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tshift;
    __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb;
    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rshift;
    __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel_done 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
    __Vdly__l06_joint_top__DOT__soc__DOT__cache_done 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done;
    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error;
    if ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 
            = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U]);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0 = 1U;
    }
    if ((2U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
                        >> 8U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1 = 1U;
    }
    if ((4U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
                        >> 0x10U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2 = 1U;
    }
    if ((8U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
               >> 0x18U);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3 = 1U;
    }
    if ((0x10U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 
            = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U]);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0 = 1U;
    }
    if ((0x20U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
                        >> 8U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1 = 1U;
    }
    if ((0x40U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
                        >> 0x10U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2 = 1U;
    }
    if ((0x80U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
               >> 0x18U);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3 = 1U;
    }
    if ((0x100U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 
            = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U]);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0 = 1U;
    }
    if ((0x200U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
                        >> 8U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1 = 1U;
    }
    if ((0x400U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
                        >> 0x10U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2 = 1U;
    }
    if ((0x800U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
               >> 0x18U);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3 = 1U;
    }
    if ((0x1000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 
            = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U]);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0 = 1U;
    }
    if ((0x2000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
                        >> 8U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1 = 1U;
    }
    if ((0x4000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
                        >> 0x10U));
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2 = 1U;
    }
    if ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 
            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
               >> 0x18U);
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 
            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                        >> 4U));
        __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3 = 1U;
    }
    if (((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_valid)) 
          & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_fault))) 
         & (3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state)))) {
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h02227dc0__0 
                = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
            if ((0xa8bfU >= (0xffffU & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received))) {
                __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h02227dc0__0;
                __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 
                    = (0xffffU & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received);
                __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0 = 1U;
            }
        }
        if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank)))) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h7b445deb__0 
                = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
            if ((0xa8bfU >= (0xffffU & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received))) {
                __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT____Vlvbound_h7b445deb__0;
                __VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 
                    = (0xffffU & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received);
                __VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0 = 1U;
            }
        }
    }
    if ((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write)) 
         & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd;
        __VdlySet__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0 = 1U;
    }
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu = 0U;
    if (((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid)) 
          & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready))) 
         & (0x2000033U == (0xfe00007fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn)))) {
        if ((4U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                          >> 0xcU)))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div = 1U;
        }
        if ((4U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                          >> 0xcU)))) {
            if ((5U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                              >> 0xcU)))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu = 1U;
            }
            if ((5U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                              >> 0xcU)))) {
                if ((6U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                  >> 0xcU)))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem = 1U;
                }
                if ((6U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                  >> 0xcU)))) {
                    if ((7U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                      >> 0xcU)))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu = 1U;
                    }
                }
            }
        }
    }
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0 
        = ((IData)(vlSelfRef.resetn) && (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid));
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (5U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (6U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (7U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xaU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xbU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xdU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xeU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0 = 1U;
    }
    if ((((IData)(vlSelfRef.resetn) & (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
         & (0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)))) {
        __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value;
        __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0 = 1U;
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3) 
         & (0x8000U > vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))) {
        if ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
            __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v0 
                = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
            __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v0 
                = (0x1fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                              >> 2U));
            __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v0 = 1U;
        }
        if ((2U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
            __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v1 
                = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata 
                            >> 8U));
            __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v1 
                = (0x1fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                              >> 2U));
            __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v1 = 1U;
        }
        if ((4U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
            __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v2 
                = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata 
                            >> 0x10U));
            __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v2 
                = (0x1fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                              >> 2U));
            __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v2 = 1U;
        }
        if ((8U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
            __VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v3 
                = (vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata 
                   >> 0x18U);
            __VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v3 
                = (0x1fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                              >> 2U));
            __VdlySet__l06_joint_top__DOT__soc__DOT__bram__v3 = 1U;
        }
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__wq 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights
        [(0x7ffU & (((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                     & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                        < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms))
                     ? ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki))
                     : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__pcpi_wait_q 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait) 
           & (IData)(vlSelfRef.resetn));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhu = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__bram_q 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__bram
        [(0x1fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                     >> 2U))];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wr = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready = 0U;
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_finish) 
         & (IData)(vlSelfRef.resetn))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wr = 1U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready = 1U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_rd 
            = (IData)(((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh)
                        ? VL_SHIFTR_QQI(64,64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd, 0x20U)
                        : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd));
    }
    vlSelfRef.line_req = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cache_done = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__accel_done = 0U;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__0__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__1__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__2__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__3__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__4__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__5__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__6__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__7__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__8__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__9__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__10__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__11__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__12__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__13__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__14__KET____DOT__weights__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__wbanks__BRA__15__KET____DOT__weights__v0;
    }
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid) {
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
                = VL_MULS_QQQ(64, VL_EXTENDS_QI(64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue), 
                              VL_EXTENDS_QI(64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult));
        }
        if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__pop) 
             & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__rx_valid))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr 
                = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr)));
        }
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__tx_write) {
            if (vlSelfRef.l06_joint_top__DOT__link__DOT__tx_ready) {
                __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 
                    = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
                __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 
                    = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw));
                __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0 = 1U;
                __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw)));
            }
        }
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tbusy) {
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc))) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc 
                    = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc) 
                                  - (IData)(1U)));
            } else if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tb))) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tbusy = 0U;
                vlSelfRef.link_return = 1U;
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift 
                    = (0x200U | (0x1ffU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift) 
                                           >> 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tb 
                    = (0xfU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tb)));
                vlSelfRef.link_return = (1U & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift) 
                                               >> 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc = 0x1b1U;
            }
        } else {
            vlSelfRef.link_return = 1U;
            if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw) 
                 != (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr))) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tb = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift 
                    = (0x200U | (vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo
                                 [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr))] 
                                 << 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tbusy = 1U;
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc = 0x1b1U;
                vlSelfRef.link_return = 0U;
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr)));
            }
        }
    } else {
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product = 0ULL;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tb = 0U;
        vlSelfRef.link_return = 1U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tc = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tbusy = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift = 0x3ffU;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift 
        = __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tshift;
    if (__VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0) {
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo[__VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0] 
            = __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__tfifo__v0;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw 
        = __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__tw;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__bram__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__bram[__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v0] 
            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__bram
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v0]) 
               | (IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v0));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__bram__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__bram[__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v1] 
            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__bram
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v1]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v1) 
                  << 8U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__bram__v2) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__bram[__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v2] 
            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__bram
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v2]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v2) 
                  << 0x10U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__bram__v3) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__bram[__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v3] 
            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__bram
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__bram__v3]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__bram__v3) 
                  << 0x18U));
    }
    if (vlSelfRef.resetn) {
        if ((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
              & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
             & (0x18U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)))) {
            if ((1U & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled = 1U;
                vlSelfRef.l06_joint_top__DOT__link__DOT__pending = 0U;
            }
            if ((4U & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled = 0U;
            }
        }
        if (((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__spi__select) 
               & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
              & (0U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))) 
             & (~ (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__busy)))) {
            vlSelfRef.flash_csn = (1U & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
        }
        if (((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__spi__select) 
               & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
              & (4U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))) 
             & (~ (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__busy)))) {
            __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift 
                = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
            __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift = 0U;
            __Vdly__l06_joint_top__DOT__spi__DOT__bit_index = 7U;
            __Vdly__l06_joint_top__DOT__spi__DOT__divider = 4U;
            __Vdly__flash_sclk = 0U;
            __Vdly__l06_joint_top__DOT__spi__DOT__busy = 1U;
            vlSelfRef.l06_joint_top__DOT__spi__DOT__done = 0U;
        }
        if (vlSelfRef.l06_joint_top__DOT__spi__DOT__busy) {
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__divider))) {
                __Vdly__l06_joint_top__DOT__spi__DOT__divider 
                    = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__divider) 
                                  - (IData)(1U)));
            } else {
                __Vdly__l06_joint_top__DOT__spi__DOT__divider = 4U;
                if (vlSelfRef.flash_sclk) {
                    __Vdly__flash_sclk = 0U;
                    if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__bit_index))) {
                        __Vdly__l06_joint_top__DOT__spi__DOT__busy = 0U;
                        vlSelfRef.l06_joint_top__DOT__spi__DOT__done = 1U;
                        vlSelfRef.l06_joint_top__DOT__spi__DOT__received 
                            = vlSelfRef.l06_joint_top__DOT__spi__DOT__rx_shift;
                    } else {
                        __Vdly__l06_joint_top__DOT__spi__DOT__bit_index 
                            = (7U & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__bit_index) 
                                     - (IData)(1U)));
                        __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift 
                            = (0xfeU & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift) 
                                        << 1U));
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift 
                        = ((0xfeU & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__rx_shift) 
                                     << 1U)) | (IData)(vlSelfRef.miso));
                    __Vdly__flash_sclk = 1U;
                }
            }
        }
        vlSelfRef.l06_joint_top__DOT__spi__DOT__rx_shift 
            = __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__bit_index 
            = __Vdly__l06_joint_top__DOT__spi__DOT__bit_index;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__divider 
            = __Vdly__l06_joint_top__DOT__spi__DOT__divider;
        vlSelfRef.flash_sclk = __Vdly__flash_sclk;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift 
            = __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__busy 
            = __Vdly__l06_joint_top__DOT__spi__DOT__busy;
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__frame_valid) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__pending = 1U;
        }
        vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_data 
            = (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__have_frame) 
                & (0xa8c0U > (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index)))
                ? ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank)
                    ? ((0xa8bfU >= (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index))
                        ? vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1
                       [vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index]
                        : 0U) : ((0xa8bfU >= (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index))
                                  ? vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0
                                 [vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index]
                                  : 0U)) : 0U);
    } else {
        vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled = 0U;
        __Vdly__flash_sclk = 0U;
        __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift = 0U;
        __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift = 0U;
        __Vdly__l06_joint_top__DOT__spi__DOT__bit_index = 0U;
        __Vdly__l06_joint_top__DOT__spi__DOT__divider = 0U;
        vlSelfRef.flash_csn = 1U;
        __Vdly__l06_joint_top__DOT__spi__DOT__busy = 0U;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__done = 0U;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__received = 0U;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__rx_shift 
            = __Vdly__l06_joint_top__DOT__spi__DOT__rx_shift;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__bit_index 
            = __Vdly__l06_joint_top__DOT__spi__DOT__bit_index;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__divider 
            = __Vdly__l06_joint_top__DOT__spi__DOT__divider;
        vlSelfRef.flash_sclk = __Vdly__flash_sclk;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift 
            = __Vdly__l06_joint_top__DOT__spi__DOT__tx_shift;
        vlSelfRef.l06_joint_top__DOT__spi__DOT__busy 
            = __Vdly__l06_joint_top__DOT__spi__DOT__busy;
        vlSelfRef.l06_joint_top__DOT__link__DOT__pending = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_data = 0U;
    }
    if (__VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0) {
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1[__VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0] 
            = __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory1__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0) {
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0[__VdlyDim0__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0] 
            = __VdlyVal__l06_joint_top__DOT__link__DOT__frame_rx__DOT__memory0__v0;
    }
    if (vlSelfRef.resetn) {
        if ((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
              & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
             & (0x18U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)))) {
            if ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__link_error = 0U;
            }
        }
        if ((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
              & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
             & (0x10U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)))) {
            if ((0xa8c0U <= vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__link_error = 1U;
            }
        }
        if ((((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault)) 
             | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__tx_overrun))) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__link_error = 1U;
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__push) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_ready) {
                __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_data;
                __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 
                    = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw));
                __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0 = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw)));
            }
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tbusy) {
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc 
                    = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc) 
                                  - (IData)(1U)));
            } else if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tb))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tbusy = 0U;
                vlSelfRef.uart_tx = 1U;
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift 
                    = (0x200U | (0x1ffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tshift) 
                                           >> 1U)));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tb 
                    = (0xfU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tb)));
                vlSelfRef.uart_tx = (1U & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tshift) 
                                           >> 1U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc = 0x35U;
            }
        } else {
            vlSelfRef.uart_tx = 1U;
            if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw) 
                 != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tb = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift 
                    = (0x200U | (vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo
                                 [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr))] 
                                 << 1U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tbusy = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc = 0x35U;
                vlSelfRef.uart_tx = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr)));
            }
        }
    } else {
        vlSelfRef.l06_joint_top__DOT__link__DOT__link_error = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tb = 0U;
        vlSelfRef.uart_tx = 1U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tc = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tbusy = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift = 0x3ffU;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tshift 
        = __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tshift;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo[__VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__tfifo__v0;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw 
        = __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__tw;
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__clear_uart) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__framing = 0U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__overrun = 0U;
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__push) {
            if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_ready)))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__overrun = 1U;
            }
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy) {
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc 
                    = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc) 
                                  - (IData)(1U)));
            } else {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc = 0x35U;
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb))) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx2) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy = 0U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb = 1U;
                    }
                } else if ((8U >= (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift 
                        = (((~ ((IData)(1U) << (7U 
                                                & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb) 
                                                   - (IData)(1U))))) 
                            & (IData)(__Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift)) 
                           | (0xffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx2) 
                                       << (7U & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb) 
                                                 - (IData)(1U))))));
                    __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb 
                        = (0xfU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb)));
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy = 0U;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx2) {
                        if ((0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx_count))) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__overrun = 1U;
                        } else {
                            __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rshift;
                            __VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 
                                = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw));
                            __VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0 = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw 
                                = (0x1fU & ((IData)(1U) 
                                            + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw)));
                        }
                    } else {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__framing = 1U;
                    }
                }
            }
        } else if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx2)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc = 0x1bU;
            __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb = 0U;
        }
    } else {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rc = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rbusy = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__framing = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__overrun = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rb 
        = __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rb;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rshift 
        = __Vdly__l06_joint_top__DOT__soc__DOT__uart__DOT__rshift;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo[__VdlyDim0__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__uart__DOT__rfifo__v0;
    }
    if (vlSelfRef.resetn) {
        if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault)))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req) {
                if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp) 
                     | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy) 
                        & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner))))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault = 1U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[3U];
                }
            }
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req) {
                if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap) 
                     | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy) 
                        & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner)))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault = 1U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[3U];
                }
            }
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy) {
                if (vlSelfRef.line_done) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U] 
                        = vlSelfRef.line_rdata[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U] 
                        = vlSelfRef.line_rdata[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U] 
                        = vlSelfRef.line_rdata[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U] 
                        = vlSelfRef.line_rdata[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel_done = 1U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache_done = 1U;
                    }
                }
            } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap) 
                        & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp)) 
                           | (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner))))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner = 1U;
                vlSelfRef.line_req = 1U;
                vlSelfRef.line_write = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw;
                vlSelfRef.line_addr = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa;
                vlSelfRef.line_wdata[0U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U];
                vlSelfRef.line_wdata[1U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U];
                vlSelfRef.line_wdata[2U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U];
                vlSelfRef.line_wdata[3U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U];
            } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp) {
                __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner = 0U;
                vlSelfRef.line_req = 1U;
                vlSelfRef.line_write = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw;
                vlSelfRef.line_addr = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca;
                vlSelfRef.line_wdata[0U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U];
                vlSelfRef.line_wdata[1U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U];
                vlSelfRef.line_wdata[2U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U];
                vlSelfRef.line_wdata[3U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U];
            }
        }
    } else {
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__busy = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__owner = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U] = 0U;
        vlSelfRef.line_req = 0U;
        vlSelfRef.line_write = 0U;
        vlSelfRef.line_addr = 0U;
        vlSelfRef.line_wdata[0U] = 0U;
        vlSelfRef.line_wdata[1U] = 0U;
        vlSelfRef.line_wdata[2U] = 0U;
        vlSelfRef.line_wdata[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache_done = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel_done = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cp;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cw;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ca;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__cd[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ap;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aw;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__aa;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__ad[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__last_owner;
    vlSelfRef.a0 = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
        [0xaU];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wr = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_rd = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_finish = 0U;
    vlSelfRef.receive_enabled = vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled;
    vlSelfRef.flash_mosi = (1U & ((IData)(vlSelfRef.l06_joint_top__DOT__spi__DOT__tx_shift) 
                                  >> 7U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_ready 
        = (0x10U != (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tw) 
                              - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__tr))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx_count 
        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw) 
                    - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__rx_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rw) 
           != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rr));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx2 
        = ((1U & (~ (IData)(vlSelfRef.resetn))) || (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx1));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__local_ready = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__pop = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__push = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__clear_uart = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__maint_req = 0U;
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_finished = 1U;
    }
    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 0U;
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__start) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running = 1U;
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
                = ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div) 
                     | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem)) 
                    & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                       >> 0x1fU)) ? (- vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                    : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1);
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
                = (0x7fffffffffffffffULL & VL_SHIFTL_QQI(63,63,32, 
                                                         ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div) 
                                                            | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem)) 
                                                           & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                                                              >> 0x1fU))
                                                           ? 
                                                          (- (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2)))
                                                           : (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2))), 0x1fU));
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient = 0U;
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk = 0x80000000U;
        } else if (((~ (0U != vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk)) 
                    & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running = 0U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wr = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_rd 
                = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div) 
                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu))
                    ? ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__outsign)
                        ? (- vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient)
                        : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient)
                    : ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__outsign)
                        ? (- vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend)
                        : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend));
        } else {
            if ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
                 <= (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend)))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
                       - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor));
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient 
                       | vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk);
            }
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
                = (0x7fffffffffffffffULL & VL_SHIFTR_QQI(63,63,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor, 1U));
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk 
                = VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk, 1U);
        }
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk;
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_waiting) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1 
                = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh) 
                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu))
                    ? VL_EXTENDS_QI(64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)
                    : (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh)
                    ? VL_EXTENDS_QI(64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2)
                    : (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2)));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd = 0ULL;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx = 0ULL;
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh)
                    ? 0x3eU : 0x1eU);
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_waiting 
                = (1U & (~ ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__pcpi_wait_q)) 
                            & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wait))));
        } else {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter 
                = (0x7fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter) 
                            - (IData)(1U)));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rd 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rd;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rdx 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rdx;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs1;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs2;
            if ((0x40U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_finish = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_waiting = 1U;
            }
        }
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter;
        if ((((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
              & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) 
             & (0x10U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)))) {
            if ((0xa8c0U > vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index 
                    = (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
            }
        }
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_valid = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 0U;
        if (vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_fault) {
            __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                = (0xffffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0U;
            vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
        } else if (vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_valid) {
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0U;
            if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
                        = ((0xd9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                            ? 1U : 0U);
                } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
                        = ((0xa6U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                            ? 2U : ((0xd9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                                     ? 1U : 0U));
                } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
                        = ((0xc3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                            ? 3U : ((0xd9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                                     ? 1U : 0U));
                } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
                        = ((0xd9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))
                            ? 1U : 0U);
                    if ((0x5aU == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data))) {
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 1U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index = 4U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok = 1U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc = 0xffffffffU;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc = 0xffffffffU;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index = 0U;
                    }
                }
            } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__value 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__crc 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = (__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__crc 
                       ^ (IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__value));
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok 
                    = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok) 
                       & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_byte_ok));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                if ((8U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
                        = ((0xffffff00U & __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id) 
                           | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data));
                } else if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
                        = ((0xffff00ffU & __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id) 
                           | ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                              << 8U));
                } else if ((0xaU == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
                        = ((0xff00ffffU & __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id) 
                           | ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                              << 0x10U));
                } else if ((0xbU == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
                        = ((0xffffffU & __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id) 
                           | ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                              << 0x18U));
                }
                if ((0x1fU == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index))) {
                    if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok) 
                         & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_byte_ok))) {
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 2U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length = 0x200U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc = 0xffffU;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok = 1U;
                    } else {
                        __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                            = (0xffffU & ((IData)(1U) 
                                          + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
                        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index 
                        = (0x3fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index)));
                }
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__Vfuncout 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc 
                    = __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__27__Vfuncout;
            } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__value 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok 
                    = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok) 
                       & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                          == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_block_header)));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__crc 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = ((IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__crc) 
                       ^ ((IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__value) 
                          << 8U));
                if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))) {
                    if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok) 
                         & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                            == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_block_header)))) {
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 3U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset = 0U;
                    } else {
                        __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                            = (0xffffU & ((IData)(1U) 
                                          + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
                        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index 
                        = (3U & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index)));
                }
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__Vfuncout 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc 
                    = __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__28__Vfuncout;
            } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__value 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__value 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received 
                    = (0x1ffffU & ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__crc 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__crc 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = ((IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__crc) 
                       ^ ((IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__value) 
                          << 8U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = (__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__crc 
                       ^ (IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__value));
                if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset) 
                     == ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length) 
                         - (IData)(1U)))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 4U;
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset 
                        = (0xffffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset)));
                }
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c 
                    = (0xffffU & ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c))
                                   ? (0x1021U ^ VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U))
                                   : VL_SHIFTL_III(16,16,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c), 1U)));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__Vfuncout 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__Vstatic__c;
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__Vfuncout 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc 
                    = __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc16_byte__29__Vfuncout;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc 
                    = __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__30__Vfuncout;
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__value 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__crc 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc;
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = (__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__crc 
                       ^ (IData)(__Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__value));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c 
                    = ((1U & vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c)
                        ? (0xedb88320U ^ VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U))
                        : VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c, 1U));
                __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__Vfuncout 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__Vstatic__c;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc 
                    = __Vfunc_l06_joint_top__DOT__link__DOT__frame_rx__DOT__crc32_byte__31__Vfuncout;
            } else if ((4U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high 
                    = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 5U;
            } else if ((5U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc) 
                     == (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high) 
                          << 8U) | (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data)))) {
                    if ((0xa8c0U == vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received)) {
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 6U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok = 1U;
                    } else {
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index 
                            = (0xffffU & ((IData)(1U) 
                                          + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index)));
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 2U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index = 0U;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length 
                            = ((0x200U > ((IData)(0xa8c0U) 
                                          - vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received))
                                ? (0xffffU & ((IData)(0xa8c0U) 
                                              - vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received))
                                : 0x200U);
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc = 0xffffU;
                        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok = 1U;
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                        = (0xffffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
                    vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
                }
            } else if ((6U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok 
                    = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok) 
                       & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                          == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_frame_crc)));
                if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
                    if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok) 
                         & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data) 
                            == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_frame_crc)))) {
                        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank 
                            = (1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank)));
                        vlSelfRef.l06_joint_top__DOT__link__DOT__good_count 
                            = (0xffffU & ((IData)(1U) 
                                          + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__good_count)));
                        vlSelfRef.l06_joint_top__DOT__link__DOT__have_frame = 1U;
                        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_id 
                            = vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id;
                        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_valid = 1U;
                        vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_crc 
                            = (~ vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc);
                    } else {
                        __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                            = (0xffffU & ((IData)(1U) 
                                          + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
                        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index 
                        = (3U & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index)));
                }
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
            }
        } else if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state))) {
            if ((0x249efU <= vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count)) {
                __Vdly__l06_joint_top__DOT__link__DOT__bad_count 
                    = (0xffffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count)));
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0U;
                vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 1U;
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count 
                    = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count);
            }
        } else if ((0x249efU <= vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count)) {
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0U;
        } else {
            __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count 
                = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count);
        }
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count 
            = __Vdly__l06_joint_top__DOT__link__DOT__bad_count;
        if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0) 
             & ((0x18U == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) 
                & (vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata 
                   >> 1U)))) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__tx_overrun = 0U;
        }
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__tx_write) {
            if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__tx_ready)))) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__tx_overrun = 1U;
            }
        }
        if (vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy) {
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc))) {
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc 
                    = (0xffffU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc) 
                                  - (IData)(1U)));
            } else {
                vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc = 0x1b1U;
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb))) {
                    if (vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2) {
                        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy = 0U;
                    } else {
                        __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb = 1U;
                    }
                } else if ((8U >= (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb))) {
                    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift 
                        = (((~ ((IData)(1U) << (7U 
                                                & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb) 
                                                   - (IData)(1U))))) 
                            & (IData)(__Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift)) 
                           | (0xffU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2) 
                                       << (7U & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb) 
                                                 - (IData)(1U))))));
                    __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb 
                        = (0xfU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb)));
                } else {
                    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy = 0U;
                    if (vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2) {
                        if ((0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx_count))) {
                            vlSelfRef.l06_joint_top__DOT__link__DOT__tx_overrun = 1U;
                        } else {
                            __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 
                                = vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift;
                            __VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 
                                = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw));
                            __VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0 = 1U;
                            vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw 
                                = (0x1fU & ((IData)(1U) 
                                            + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw)));
                        }
                    }
                }
            }
        } else if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2)))) {
            vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy = 1U;
            vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc = 0xd9U;
            __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb = 0U;
        }
    } else {
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__running;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__dividend;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__divisor;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__quotient_msk;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_waiting = 1U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter 
            = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__mul_counter;
        vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_index = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__published_bank = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__good_count = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__bad_count = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc = 0xffffffffU;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc = 0xffffffffU;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc = 0xffffU;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok = 1U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok = 1U;
        __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok = 1U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__have_frame = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_valid = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_pulse = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_id = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__pixel_crc = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__magic_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__gap_count;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__incoming_id;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixel_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_offset;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_crc_high;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_ok;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__state 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__state;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__pixels_received;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length;
        vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index 
            = __Vdly__l06_joint_top__DOT__link__DOT__frame_rx__DOT__header_index;
        vlSelfRef.l06_joint_top__DOT__link__DOT__bad_count 
            = __Vdly__l06_joint_top__DOT__link__DOT__bad_count;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rc = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rbusy = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__tx_overrun = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rb 
        = __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rb;
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift 
        = __Vdly__l06_joint_top__DOT__link__DOT__return_uart__DOT__rshift;
    if (__VdlySet__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0) {
        l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo[__VdlyDim0__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0] 
            = __VdlyVal__l06_joint_top__DOT__link__DOT__return_uart__DOT__rfifo__v0;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__tx_ready 
        = (0x10U != (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tw) 
                              - (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__tr))));
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold = 0U;
        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid) 
                    & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__local_ready = 1U;
            if ((0x8000U <= vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                if ((0x20000000U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                    if ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__push = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_data 
                            = (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata);
                    } else {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__pop = 1U;
                    }
                } else if ((0x20000004U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                    if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__clear_uart = 1U;
                    }
                } else if ((0x20000008U != vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                    if ((0x20000010U == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                        if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
                            if ((((1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata) 
                                  & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy))) 
                                 & (0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))) {
                                __Vdly__l06_joint_top__DOT__soc__DOT__maint_req = 1U;
                                vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_finished = 0U;
                            } else {
                                vlSelfRef.l06_joint_top__DOT__soc__DOT__address_fault = 1U;
                            }
                        }
                    } else if ((0x2000000cU == vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) {
                        if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb))) {
                            vlSelfRef.progress = vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata;
                        }
                    } else if ((((0x200001U != (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                >> 8U)) 
                                 & (0x100001U != (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                  >> 9U))) 
                                | ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)) 
                                   & (~ (0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)))))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__address_fault = 1U;
                    }
                }
            }
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 1U;
            }
        } else if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_byte;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[0U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[1U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[2U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[3U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_mask;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 1U;
            }
        } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 0U;
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines 
                        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines);
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                           << 4U);
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 2U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
                }
            } else if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode))) {
                if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv) 
                     & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                        == (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                         >> 4U))))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
                } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv) 
                            & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rt 
                               == (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                                >> 4U))))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines 
                        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines);
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr 
                        = (0x3fffff0U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved);
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 3U;
                }
            } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv) 
                        & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                           == (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                            >> 4U))))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 4U;
            } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines 
                    = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                       << 4U);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[0U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[1U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[2U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[3U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 2U;
            } else if (((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode)) 
                        & (0xffffU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm)))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                    = (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                    >> 4U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
            } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv) 
                        & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rt 
                           == (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                            >> 4U))))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[0U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[1U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[2U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[3U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                    = (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                    >> 4U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 4U;
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines 
                    = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr 
                    = (0x3fffff0U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved);
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 3U;
            }
        } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_done) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 1U;
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state 
                        = ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode))
                            ? 5U : 1U);
                }
            }
        } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_done) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 1U;
                } else if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rt 
                        = (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                        >> 4U));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt 
                        = (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
                                        >> 4U));
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 4U;
                }
            }
        } else if ((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode))) {
                if ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                        = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U]) 
                           | (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U]));
                }
                if ((2U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                        = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U]) 
                           | (0xff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U]));
                }
                if ((4U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                        = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U]) 
                           | (0xff0000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U]));
                }
                if ((8U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] 
                        = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U]) 
                           | (0xff000000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U]));
                }
                if ((0x10U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                        = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U]) 
                           | (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U]));
                }
                if ((0x20U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                        = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U]) 
                           | (0xff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U]));
                }
                if ((0x40U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                        = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U]) 
                           | (0xff0000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U]));
                }
                if ((0x80U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] 
                        = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U]) 
                           | (0xff000000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U]));
                }
                if ((0x100U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                        = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U]) 
                           | (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U]));
                }
                if ((0x200U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                        = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U]) 
                           | (0xff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U]));
                }
                if ((0x400U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                        = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U]) 
                           | (0xff0000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U]));
                }
                if ((0x800U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] 
                        = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U]) 
                           | (0xff000000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U]));
                }
                if ((0x1000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                        = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U]) 
                           | (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U]));
                }
                if ((0x2000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                        = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U]) 
                           | (0xff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U]));
                }
                if ((0x4000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                        = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U]) 
                           | (0xff0000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U]));
                }
                if ((0x8000U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] 
                        = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U]) 
                           | (0xff000000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U]));
                }
            } else {
                VL_ASSIGNSEL_WI(128, 8, (0x7fU & VL_SHIFTL_III(7,32,32, 
                                                               (0xfU 
                                                                & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved), 3U)), vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data);
            }
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 0U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 5U;
        } else if ((5U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 1U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 0U;
        } else {
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = 1U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 1U;
        }
    } else {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__local_ready = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold = 0U;
        vlSelfRef.progress = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__address_fault = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__tx_data = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__maint_req = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_finished = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wv = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rt = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wt = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rb[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__wb[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_req = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_write = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_addr = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_data[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_done 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel_done;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__mode;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__saved;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__byte_data;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vd[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__vm;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__state;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__memory__DOT__rv;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__write_lines;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_lines;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs1 
        = VL_SHIFTR_QQI(64,64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1, 1U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__next_rs2 
        = VL_SHIFTL_QQI(64,64,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2, 1U);
    l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__this_rs2 
        = ((1U & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs1))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__rs2
            : 0ULL);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__pcpi_wait_q 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wait;
    vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_frame_crc 
        = (0xffU & VL_SHIFTR_III(8,32,32, (~ vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc), 
                                 VL_SHIFTL_III(32,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__frame_crc_index), 3U)));
    vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__expected_block_header 
        = (0xffU & ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                     ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index)
                     : ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                         ? ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_index) 
                            >> 8U) : ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_header_index))
                                       ? (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length)
                                       : ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__frame_rx__DOT__block_length) 
                                          >> 8U)))));
    if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
        vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rr = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx_count 
        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rw) 
                    - (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rr)));
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx2 
        = ((1U & (~ (IData)(vlSelfRef.resetn))) || (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx1));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__uart__DOT__rx1 
        = ((1U & (~ (IData)(vlSelfRef.resetn))) || (IData)(vlSelfRef.uart_rx));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid = 0U;
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__start) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__outsign 
                = ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div) 
                     & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                         >> 0x1fU) != (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                                       >> 0x1fU))) 
                    & (0U != vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2)) 
                   | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem) 
                      & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                         >> 0x1fU)));
        }
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault = 0U;
        if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid) 
             & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__accept))) {
            __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0U;
        }
        if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state))) {
            vlSelfRef.link_ack = 0U;
            if ((0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier))) {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 1U;
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier)));
            }
        } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state))) {
            vlSelfRef.link_ack = 0U;
            if (vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_sync) {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
            } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier))) {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 2U;
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier)));
            }
        } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_sync) {
                if (((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__accept) 
                     & (~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid)))) {
                    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data 
                        = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_sync;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 1U;
                    vlSelfRef.link_ack = 1U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 3U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
                } else if ((0xc34fU <= vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer)) {
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
                    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault = 1U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 1U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer 
                        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer);
                }
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
            }
        } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_sync) {
                if ((0xc34fU <= vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer)) {
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
                    vlSelfRef.link_ack = 0U;
                    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault = 1U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 1U;
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
                } else {
                    __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer 
                        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer);
                }
            } else {
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
                vlSelfRef.link_ack = 0U;
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 1U;
                __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
            }
        } else {
            __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
            __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 0U;
            vlSelfRef.link_ack = 0U;
            __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0U;
        }
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 0U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata = 0U;
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_req) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 1U;
            }
        } else {
            if (((((((((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)) 
                       | (1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                      | (2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                     | (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                    | (5U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                   | (6U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                  | (7U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                 | (8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)))) {
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_req) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 7U;
                    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                            = (0x3ffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr);
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 1U;
                    }
                } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer = 0U;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__hit) {
                        if ((0U == (3U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                          >> 2U)))) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q0;
                        } else if ((1U == (3U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                                 >> 2U)))) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q1;
                        } else if ((2U == (3U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                                 >> 2U)))) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2;
                        } else if ((3U == (3U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                                 >> 2U)))) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3;
                        }
                        if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ws))) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                                                                >> 5U)] 
                                = (__Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                    >> 5U)] | ((IData)(1U) 
                                               << (0x1fU 
                                                   & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si))));
                        }
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 6U;
                    } else if ((1U & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[
                                       ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                        >> 5U)] & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                                       ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                        >> 5U)]) >> 
                                      (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si))))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr 
                            = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__tag
                                [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si] 
                                << 0xcU) | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                            << 4U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[0U] 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q0;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[1U] 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q1;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[2U] 
                            = (IData)((((QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3)) 
                                        << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2))));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[3U] 
                            = (IData)(((((QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3)) 
                                         << 0x20U) 
                                        | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2))) 
                                       >> 0x20U));
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 2U;
                    } else {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write = 0U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr 
                            = (0x3fffff0U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved);
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 4U;
                    }
                } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done) {
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata = 0U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 6U;
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                                                                >> 5U)] 
                                = ((~ ((IData)(1U) 
                                       << (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si)))) 
                                   & __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                    >> 5U)]);
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer = 0U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write = 0U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr 
                                = (0x3fffff0U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved);
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 4U;
                        }
                    }
                } else if ((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done) {
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error) {
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 1U;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata = 0U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 6U;
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                                                                >> 5U)] 
                                = ((~ ((IData)(1U) 
                                       << (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si)))) 
                                   & __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                    >> 5U)]);
                            __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 
                                = (0x3fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                              >> 0xcU));
                            __VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si;
                            __VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0 = 1U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                                                                >> 5U)] 
                                = (__Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[
                                   ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si) 
                                    >> 5U)] | ((IData)(1U) 
                                               << (0x1fU 
                                                   & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si))));
                            __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 5U;
                        }
                    }
                } else if ((5U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 1U;
                } else if ((6U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0U;
                } else if ((7U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 8U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer = 0U;
                    if ((1U & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[
                                ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                                 >> 5U)] & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                                ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                                 >> 5U)]) >> (0x1fU 
                                              & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi))))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr 
                            = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__tag
                                [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi] 
                                << 0xcU) | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                                            << 4U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[0U] 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q0;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[1U] 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q1;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[2U] 
                            = (IData)((((QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3)) 
                                        << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2))));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[3U] 
                            = (IData)(((((QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3)) 
                                         << 0x20U) 
                                        | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2))) 
                                       >> 0x20U));
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 9U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0xaU;
                    }
                }
            } else if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 0U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0xaU;
                    }
                }
            } else if ((0xaU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                                                                        >> 5U)] 
                    = ((~ ((IData)(1U) << (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi)))) 
                       & __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[
                       ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                        >> 5U)]);
                __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                                                                         >> 5U)] 
                    = ((~ ((IData)(1U) << (0x1fU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi)))) 
                       & __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[
                       ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi) 
                        >> 5U)]);
                if ((0xffU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi 
                        = (0xffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi)));
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 7U;
                }
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0U;
            }
            if ((((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)) 
                  | (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) 
                 | (9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state)))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer 
                    = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__timer);
                if (((0x4c4b40U == vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__timer) 
                     & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done)))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata = 0U;
                    if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 0U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 1U;
                    }
                    __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 6U;
                }
            }
        }
    } else {
        __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer = 0U;
        vlSelfRef.link_ack = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_data = 0U;
        __Vdly__l06_joint_top__DOT__link__DOT__byte_valid = 0U;
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[0U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[0U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[1U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[1U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[2U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[2U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[3U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[3U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[4U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[4U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[5U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[5U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[6U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[6U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[7U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[7U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_done = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[0U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[0U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[1U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[1U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[2U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[2U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[3U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[3U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[4U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[4U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[5U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[5U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[6U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[6U];
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[7U] 
            = Vl06_joint_top__ConstPool__CONST_h9e67c271_0[7U];
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_req = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_write = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_addr = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_data[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_rdata = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws = 0U;
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) 
         & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_timer = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_maskirq = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_getq = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_setq = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_fence 
            = ((0xfU == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)) 
               & (~ (0U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                  >> 0xcU)))));
    }
    if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_fence = 0U;
    }
    if ((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid)) 
         & (0x2000033U == (0xfe00007fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn)))) {
        if ((0U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                          >> 0xcU)))) {
            if ((1U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                              >> 0xcU)))) {
                if ((2U != (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                  >> 0xcU)))) {
                    if ((3U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                      >> 0xcU)))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhu = 1U;
                    }
                }
                if ((2U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                                  >> 0xcU)))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu = 1U;
                }
            }
            if ((1U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                              >> 0xcU)))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh = 1U;
            }
        }
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1 
            = (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                        >> 0xfU));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_waitirq = 0U;
    }
    if (vlSelfRef.resetn) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_busy) {
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks 
                = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ticks);
        }
        if (((((((((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                   | (1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                  | (0x22U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                 | (0x23U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                | (2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
               | (3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
              | (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
             | (5U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))) {
            if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we) 
                      & (4U == (0xfcU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr))) 
                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata)) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__finished = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 1U;
                }
            } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes 
                    = ((0x10U > vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0xdU]) ? (0x1fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                   [0xdU]) : 0x10U);
                if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault) 
                     | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 4U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                } else if ((1U & (((((((((((((((((1U 
                                                  > 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0U]) 
                                                 | (3U 
                                                    < 
                                                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                    [0U])) 
                                                | (~ 
                                                   (0U 
                                                    != 
                                                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                    [8U]))) 
                                               | (~ 
                                                  (0U 
                                                   != 
                                                   vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [9U]))) 
                                              | (~ 
                                                 (0U 
                                                  != 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0xaU]))) 
                                             | (~ (0U 
                                                   != 
                                                   vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [0xbU]))) 
                                            | (~ (0U 
                                                  != 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0xcU]))) 
                                           | (~ (0U 
                                                 != 
                                                 vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                 [0xdU]))) 
                                          | (0xc0U 
                                             < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                             [8U])) 
                                         | (0xc0U < 
                                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [9U])) 
                                        | (0xc0U < 
                                           vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                           [0xbU])) 
                                       | (0xc0U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                          [0xcU])) 
                                      | (0x400U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                         [0xaU])) | 
                                     (0x400U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0xdU])) | VL_GTS_III(32, 0xffffff81U, 
                                                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                            [0x15U])) 
                                   | VL_LTS_III(32, 0x7fU, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0x16U])) 
                                  | VL_GTS_III(32, 
                                               vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                               [0x15U], 
                                               vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                               [0x16U])))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane_product;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane_product;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane_product;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x22U;
                }
            } else if ((0x22U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements_product;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_elements_product;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms_product;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x23U;
            } else if ((0x23U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise 
                    = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x14U] == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0xaU]) & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                   [0xdU] == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                   [0xaU]));
                if ((1U & (((~ ([&]() {
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__length 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements;
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__base 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [1U];
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__Vfuncout 
                                                = (
                                                   (0x4000000U 
                                                    > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__base) 
                                                   & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__length 
                                                      <= 
                                                      ((IData)(0x4000000U) 
                                                       - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__base)));
                                        }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__13__Vfuncout))) 
                            | (~ ([&]() {
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__length 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__base 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [3U];
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__Vfuncout 
                                                = (
                                                   (0x4000000U 
                                                    > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__base) 
                                                   & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__length 
                                                      <= 
                                                      ((IData)(0x4000000U) 
                                                       - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__base)));
                                        }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__14__Vfuncout)))) 
                           | ([&]() {
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__bn 
                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__b 
                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                        [3U];
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__an 
                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements;
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__a 
                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                        [1U];
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__Vfuncout 
                                        = ((__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__a 
                                            < (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__b 
                                               + __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__bn)) 
                                           & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__b 
                                              < (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__a 
                                                 + __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__an)));
                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__15__Vfuncout))))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                } else if ((1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0U])) {
                    if ((1U & (((((((((((((((((((~ 
                                                 (0U 
                                                  != 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0xeU])) 
                                                | (~ 
                                                   (0U 
                                                    != 
                                                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                    [0xfU]))) 
                                               | (7U 
                                                  < 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0xeU])) 
                                              | (7U 
                                                 < 
                                                 vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                 [0xfU])) 
                                             | (~ (0U 
                                                   != 
                                                   vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [0x10U]))) 
                                            | (~ (0U 
                                                  != 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                  [0x11U]))) 
                                           | (2U < 
                                              vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                              [0x10U])) 
                                          | (2U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                             [0x11U])) 
                                         | (7U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0x12U])) 
                                        | (7U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                           [0x13U])) 
                                       | (~ ((1U == 
                                              vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                              [0x14U]) 
                                             | ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                 [0x14U] 
                                                 == 
                                                 vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                 [0xaU]) 
                                                & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [0xdU] 
                                                   == 
                                                   vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                   [0xaU]))))) 
                                      | (0x800U < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms)) 
                                     | (~ ([&]() {
                                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__length 
                                                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_bytes;
                                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__base 
                                                                        = 
                                                                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                        [4U];
                                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__Vfuncout 
                                                                        = 
                                                                        ((0x4000000U 
                                                                          > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__base) 
                                                                         & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__length 
                                                                            <= 
                                                                            ((IData)(0x4000000U) 
                                                                             - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__base)));
                                                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__16__Vfuncout)))) 
                                    | (~ ([&]() {
                                                                __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__length 
                                                                    = 
                                                                    VL_SHIFTL_III(32,32,32, 
                                                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                                [0xdU], 2U);
                                                                __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__base 
                                                                    = 
                                                                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                    [5U];
                                                                __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__Vfuncout 
                                                                    = 
                                                                    ((0x4000000U 
                                                                      > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__base) 
                                                                     & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__length 
                                                                        <= 
                                                                        ((IData)(0x4000000U) 
                                                                         - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__base)));
                                                            }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__17__Vfuncout)))) 
                                   | (~ ([&]() {
                                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__length 
                                                                = 
                                                                VL_SHIFTL_III(32,32,32, 
                                                                              vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                              [0xdU], 2U);
                                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__base 
                                                                = 
                                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                [6U];
                                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__Vfuncout 
                                                                = 
                                                                ((0x4000000U 
                                                                  > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__base) 
                                                                 & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__length 
                                                                    <= 
                                                                    ((IData)(0x4000000U) 
                                                                     - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__base)));
                                                        }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__18__Vfuncout)))) 
                                  | (~ ([&]() {
                                                        __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__length 
                                                            = 
                                                            VL_SHIFTL_III(32,32,32, 
                                                                          vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                          [0xdU], 2U);
                                                        __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__base 
                                                            = 
                                                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                            [7U];
                                                        __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__Vfuncout 
                                                            = 
                                                            ((0x4000000U 
                                                              > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__base) 
                                                             & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__length 
                                                                <= 
                                                                ((IData)(0x4000000U) 
                                                                 - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__base)));
                                                    }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__19__Vfuncout)))) 
                                 | (0U != (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                           [5U]))) 
                                | (0U != (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                          [6U]))) | 
                               (0U != (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                       [7U]))))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 2U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 2U;
                    }
                } else if ((1U & ((((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
                                     != vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements) 
                                    | (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                       [0x17U] >> 0x1fU)) 
                                   | (0x3eU < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0x18U])) | (
                                                   (2U 
                                                    == 
                                                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                    [0U]) 
                                                   & ((((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                         [0x19U] 
                                                         >> 0x1fU) 
                                                        | (0x3eU 
                                                           < 
                                                           vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                           [0x1aU])) 
                                                       | (~ 
                                                          ([&]() {
                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__length 
                                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__base 
                                                        = 
                                                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                        [2U];
                                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__Vfuncout 
                                                        = 
                                                        ((0x4000000U 
                                                          > __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__base) 
                                                         & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__length 
                                                            <= 
                                                            ((IData)(0x4000000U) 
                                                             - __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__base)));
                                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__span_ok__20__Vfuncout)))) 
                                                      | ([&]() {
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__bn 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__b 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [3U];
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__an 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__a 
                                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [2U];
                                            __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__Vfuncout 
                                                = (
                                                   (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__a 
                                                    < 
                                                    (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__b 
                                                     + __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__bn)) 
                                                   & (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__b 
                                                      < 
                                                      (__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__a 
                                                       + __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__an)));
                                        }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__overlap__21__Vfuncout))))))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 2U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state 
                        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elem_vector)
                            ? 0x18U : 0x13U);
                }
            } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                    = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [4U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_offset) 
                       + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 3U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [4U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_offset) 
                                     + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi)));
            } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    VL_SHIFTR_WWI(128,128,32, __Vtemp_3, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                  VL_SHIFTL_III(32,32,32, 
                                                (0xfU 
                                                 & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value 
                        = (0xffU & __Vtemp_3[0U]);
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 4U;
                    VL_SHIFTR_WWI(128,128,32, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                  VL_SHIFTL_III(32,32,32, 
                                                (0xfU 
                                                 & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left 
                        = (0x1fU & ((IData)(0x10U) 
                                    - (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address)));
                }
            } else if ((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi)) 
                     < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi 
                        = (0x7ffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi)));
                    if ((1U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left 
                            = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left) 
                                        - (IData)(1U)));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value 
                            = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U] 
                                        >> 8U));
                        VL_SHIFTR_WWI(128,128,32, __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line, 8U);
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 2U;
                    }
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0U;
                    if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)) 
                         < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane 
                            = (0x1fU & ((IData)(1U) 
                                        + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 2U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 5U;
                    }
                }
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                    = (((0x1aU >= (0x1fU & ((IData)(5U) 
                                            + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel))))
                         ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [(0x1fU & ((IData)(5U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)))]
                         : 0U) + VL_SHIFTL_III(32,32,32, 
                                               ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob) 
                                                + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)), 2U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 6U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & (((0x1aU >= (0x1fU 
                                                 & ((IData)(5U) 
                                                    + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel))))
                                       ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [(0x1fU & ((IData)(5U) 
                                                 + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)))]
                                       : 0U) + VL_SHIFTL_III(26,32,32, 
                                                             ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob) 
                                                              + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)), 2U)));
            }
        } else if (((((((((6U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                          | (7U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                         | (0x20U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                        | (0x21U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                       | (8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                      | (9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                     | (0xaU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                    | (0xbU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))) {
            if ((6U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    if (((((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)) 
                           & (0x7fffffffULL < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias_bound)) 
                          | ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)) 
                             & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U] 
                                >> 0x1fU))) | ((2U 
                                                == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)) 
                                               & (0x3eU 
                                                  < 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U])))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 3U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
                    } else {
                        if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel))) {
                            __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U];
                            __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 
                                = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane));
                            __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0 = 1U;
                        } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel))) {
                            __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U];
                            __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 
                                = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane));
                            __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0 = 1U;
                        } else {
                            __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 
                                = (0x3fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U]);
                            __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 
                                = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane));
                            __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0 = 1U;
                        }
                        if ((2U > (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel))) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel 
                                = (3U & ((IData)(1U) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel)));
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 5U;
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel = 0U;
                            if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)) 
                                 < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane 
                                    = (0x1fU & ((IData)(1U) 
                                                + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)));
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 5U;
                            } else {
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0U;
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y = 0U;
                                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 7U;
                            }
                        }
                    }
                }
            } else if ((7U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0U];
                __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0 = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x20U;
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [1U];
                __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1 = 1U;
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v2 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [2U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v3 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [3U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v4 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [4U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v5 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [5U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v6 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [6U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v7 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [7U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v8 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [8U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v9 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [9U];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v10 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xaU];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v11 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xbU];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v12 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xcU];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v13 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xdU];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v14 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xeU];
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v15 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias
                    [0xfU];
            } else if ((0x20U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_pixel 
                    = (0xfffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_row_product 
                                   + VL_EXTENDS_II(20,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ix))));
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside 
                    = (((VL_LTES_III(32, 0U, VL_EXTENDS_II(32,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__iy))) 
                         & VL_LTES_III(32, 0U, VL_EXTENDS_II(32,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ix)))) 
                        & VL_LTS_III(32, VL_EXTENDS_II(32,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__iy)), 
                                     vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [8U])) & VL_LTS_III(32, 
                                                         VL_EXTENDS_II(32,11, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ix)), 
                                                         vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                         [9U]));
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x21U;
            } else if ((0x21U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address 
                    = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [1U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_byte_offset) 
                       + ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise)
                           ? (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)
                           : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci)));
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 8U;
            } else if ((8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside) {
                    if ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid) 
                          & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_tag 
                             == (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address 
                                              >> 4U)))) 
                         & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise)) 
                            | (0x10U >= ((0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes)))))) {
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise) {
                            VL_SHIFTR_WWI(128,128,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                        } else {
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_4, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xffU & __Vtemp_4[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_5, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xff00U & (__Vtemp_5[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_6, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_6[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_7, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (__Vtemp_7[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_8, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xffU & __Vtemp_8[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_9, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xff00U & (__Vtemp_9[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_10, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_10[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_11, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (__Vtemp_11[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_12, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xffU & __Vtemp_12[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_13, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xff00U & (__Vtemp_13[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_14, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_14[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_15, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (__Vtemp_15[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_16, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xffU & __Vtemp_16[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_17, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xff00U & (__Vtemp_17[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_18, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_18[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_19, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (__Vtemp_19[0U] 
                                      << 0x18U));
                        }
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 9U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                            = (0x3ffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address);
                    }
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
                }
            } else if ((9U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_tag 
                        = (0x3fffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                                        >> 4U));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid = 1U;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise) {
                        if ((0x10U >= ((0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address) 
                                       + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes)))) {
                            VL_SHIFTR_WWI(128,128,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U] 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U] 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U] 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U] 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xaU;
                        }
                    } else {
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_20, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                               | (0xffU & __Vtemp_20[0U]));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_21, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                               | (0xff00U & (__Vtemp_21[0U] 
                                             << 8U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_22, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                               | (0xff0000U & (__Vtemp_22[0U] 
                                               << 0x10U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_23, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                               | (__Vtemp_23[0U] << 0x18U));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_24, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                               | (0xffU & __Vtemp_24[0U]));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_25, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                               | (0xff00U & (__Vtemp_25[0U] 
                                             << 8U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_26, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                               | (0xff0000U & (__Vtemp_26[0U] 
                                               << 0x10U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_27, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                               | (__Vtemp_27[0U] << 0x18U));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_28, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                               | (0xffU & __Vtemp_28[0U]));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_29, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                               | (0xff00U & (__Vtemp_29[0U] 
                                             << 8U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_30, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                               | (0xff0000U & (__Vtemp_30[0U] 
                                               << 0x10U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_31, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                               | (__Vtemp_31[0U] << 0x18U));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                               | (0xffU & __Vtemp_32[0U]));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_33, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                               | (0xff00U & (__Vtemp_33[0U] 
                                             << 8U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_34, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                               | (0xff0000U & (__Vtemp_34[0U] 
                                               << 0x10U)));
                        VL_SHIFTR_WWI(128,128,32, __Vtemp_35, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                                      VL_SHIFTL_III(32,32,32, 
                                                    (0xfU 
                                                     & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                               | (__Vtemp_35[0U] << 0x18U));
                    }
                }
            } else if ((0xaU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & ((IData)(0x10U) 
                                     + (0x3fffff0U 
                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address)));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xbU;
            } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                __Vtemp_36[0U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U];
                __Vtemp_36[1U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U];
                __Vtemp_36[2U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U];
                __Vtemp_36[3U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U];
                __Vtemp_36[4U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
                __Vtemp_36[5U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
                __Vtemp_36[6U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
                __Vtemp_36[7U] = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
                VL_SHIFTR_WWI(256,256,32, __Vtemp_37, __Vtemp_36, 
                              VL_SHIFTL_III(32,32,32, 
                                            (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                    = __Vtemp_37[0U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                    = __Vtemp_37[1U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                    = __Vtemp_37[2U];
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                    = __Vtemp_37[3U];
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
            }
        } else if (((((((((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                          | (0xdU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                         | (0xeU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                        | (0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                       | (0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                      | (0x13U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                     | (0x14U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                    | (0x15U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))) {
            if ((0xcU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if ((0U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [0U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16 = 1U;
                }
                if ((1U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [1U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [1U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17 = 1U;
                }
                if ((2U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [2U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [2U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18 = 1U;
                }
                if ((3U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [3U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [3U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19 = 1U;
                }
                if ((4U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [4U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [4U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20 = 1U;
                }
                if ((5U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [5U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [5U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21 = 1U;
                }
                if ((6U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [6U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [6U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22 = 1U;
                }
                if ((7U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [7U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [7U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23 = 1U;
                }
                if ((8U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [8U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [8U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24 = 1U;
                }
                if ((9U < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [9U] + VL_EXTENDS_II(32,16, 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                [9U]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25 = 1U;
                }
                if ((0xaU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xaU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xaU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26 = 1U;
                }
                if ((0xbU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xbU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xbU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27 = 1U;
                }
                if ((0xcU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xcU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xcU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28 = 1U;
                }
                if ((0xdU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xdU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xdU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29 = 1U;
                }
                if ((0xeU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xeU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xeU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30 = 1U;
                }
                if ((0xfU < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                           [0xfU] + VL_EXTENDS_II(32,16, 
                                                  vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_product
                                                  [0xfU]));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31 = 1U;
                }
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count 
                       + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes));
                if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)) 
                     == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state 
                        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__conv_vector)
                            ? 0x1cU : 0xdU);
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki 
                        = (0x7ffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki)));
                    if (((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise)) 
                         & (((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci)) 
                            < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xaU]))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci 
                            = (0x7ffU & ((IData)(1U) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address;
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fast_mac) {
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_38, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xffU & __Vtemp_38[0U]));
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xcU;
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_39, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xff00U & (__Vtemp_39[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_40, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_40[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_41, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U]) 
                                   | (__Vtemp_41[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_42, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xffU & __Vtemp_42[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_43, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xff00U & (__Vtemp_43[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_44, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_44[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_45, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U]) 
                                   | (__Vtemp_45[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_46, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xffU & __Vtemp_46[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_47, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xff00U & (__Vtemp_47[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_48, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_48[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_49, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U]) 
                                   | (__Vtemp_49[0U] 
                                      << 0x18U));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_50, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xffU & __Vtemp_50[0U]));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_51, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xff00U & (__Vtemp_51[0U] 
                                                 << 8U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_52, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (0xff0000U & (
                                                   __Vtemp_52[0U] 
                                                   << 0x10U)));
                            VL_SHIFTR_WWI(128,128,32, __Vtemp_53, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache, 
                                          VL_SHIFTL_III(32,32,32, 
                                                        (0xfU 
                                                         & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address), 3U));
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] 
                                = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U]) 
                                   | (__Vtemp_53[0U] 
                                      << 0x18U));
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 8U;
                        }
                    } else {
                        if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx)) 
                             < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                             [0xfU])) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx 
                                = (7U & ((IData)(1U) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx)));
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky 
                                = (7U & ((IData)(1U) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ky)));
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx = 0U;
                        }
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x20U;
                    }
                }
            } else if ((0xdU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid = 1U;
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))];
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__scalar;
                    if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0x17U];
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                            = (0x3fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                               [0x18U]);
                    } else {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0x19U];
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                            = (0x3fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                               [0x1aU]);
                    }
                }
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xeU;
            } else if ((0xeU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qdone) {
                    if (((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode)) 
                         & (2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0U]))) {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x15U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte 
                            = ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode))
                                ? ([&]() {
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v 
                                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_sum;
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__Vfuncout 
                                        = (0xffU & 
                                           (VL_LTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v, 
                                                       VL_EXTENDS_QI(64,32, 
                                                                     vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                     [0x15U]))
                                             ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0x15U]
                                             : (VL_GTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v, 
                                                           VL_EXTENDS_QI(64,32, 
                                                                         vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                         [0x16U]))
                                                 ? 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0x16U]
                                                 : (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__v))));
                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__22__Vfuncout))
                                : ([&]() {
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v 
                                        = (((QData)((IData)(
                                                            (- (IData)(
                                                                       (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                                                                        >> 0x1fU))))) 
                                            << 0x20U) 
                                           | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult)));
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__Vfuncout 
                                        = (0xffU & 
                                           (VL_LTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v, 
                                                       VL_EXTENDS_QI(64,32, 
                                                                     vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                     [0x15U]))
                                             ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0x15U]
                                             : (VL_GTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v, 
                                                           VL_EXTENDS_QI(64,32, 
                                                                         vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                         [0x16U]))
                                                 ? 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0x16U]
                                                 : (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__v))));
                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__23__Vfuncout)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xfU;
                    }
                }
            } else if ((0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_byte 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & ((1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0U]) ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_address
                                      : (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                         [3U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx)));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x10U;
            } else if ((0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    if ((1U != vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                         [0U])) {
                        if ((((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx) 
                             < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements)) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
                                = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx);
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x13U;
                        } else {
                            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x11U;
                        }
                    } else if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)) 
                                < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane 
                            = (0x1fU & ((IData)(1U) 
                                        + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xdU;
                    } else if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)) 
                                < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                [0xcU])) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x 
                            = (0xffU & ((IData)(1U) 
                                        + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 7U;
                    } else if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y)) 
                                < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                [0xbU])) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y 
                            = (0xffU & ((IData)(1U) 
                                        + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 7U;
                    } else if ((((IData)(0x10U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                                < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                [0xdU])) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob 
                            = (0x7ffU & ((IData)(0x10U) 
                                         + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes 
                            = ((0x10U > ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                          [0xdU] - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                                         - (IData)(0x10U)))
                                ? (0x1fU & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                             [0xdU] 
                                             - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                                            - (IData)(0x10U)))
                                : 0x10U);
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 2U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x11U;
                    }
                }
            } else if ((0x13U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                       [1U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x14U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [1U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx));
            } else if ((0x14U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__scalar 
                        = VL_EXTENDS_II(32,8, (0xffU 
                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U]));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xdU;
                }
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                       [2U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x16U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [2U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx));
            }
        } else if (((((((((0x16U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)) 
                          | (0x11U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                         | (0x12U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                        | (0x18U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                       | (0x19U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                      | (0x1aU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                     | (0x1bU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
                    | (0x1cU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state)))) {
            if ((0x16U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__scalar 
                        = VL_EXTENDS_II(32,8, (0xffU 
                                               & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U]));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = 2U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0xdU;
                }
            } else if ((0x11U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 2U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x12U;
            } else if ((0x12U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__finished = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0U;
                }
            } else if ((0x18U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [1U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x19U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount 
                    = ((0x10U > (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
                                 - vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx))
                        ? (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
                                    - vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx))
                        : 0x10U);
            } else if ((0x19U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state 
                        = ((2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0U]) ? 0x1aU : 0x1cU);
                }
            } else if ((0x1aU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                    = (0x3ffffffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [2U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1bU;
            } else if ((0x1bU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U] 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1cU;
                }
            } else {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1dU;
            }
        } else if ((0x1dU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
            if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued) 
                 < (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued)));
                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid = 1U;
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued))];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued))];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts
                        [(0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued))];
                } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase))) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue 
                        = VL_EXTENDS_II(32,8, (0xffU 
                                               & (((0U 
                                                    == 
                                                    (0x1fU 
                                                     & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U)))
                                                    ? 0U
                                                    : 
                                                   (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[
                                                    (((IData)(7U) 
                                                      + 
                                                      (0x7fU 
                                                       & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))) 
                                                     >> 5U)] 
                                                    << 
                                                    ((IData)(0x20U) 
                                                     - 
                                                     (0x1fU 
                                                      & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))))) 
                                                  | (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[
                                                     (3U 
                                                      & (VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U) 
                                                         >> 5U))] 
                                                     >> 
                                                     (0x1fU 
                                                      & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))))));
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x17U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                        = (0x3fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                           [0x18U]);
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue 
                        = VL_EXTENDS_II(32,8, (0xffU 
                                               & (((0U 
                                                    == 
                                                    (0x1fU 
                                                     & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U)))
                                                    ? 0U
                                                    : 
                                                   (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[
                                                    (((IData)(7U) 
                                                      + 
                                                      (0x7fU 
                                                       & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))) 
                                                     >> 5U)] 
                                                    << 
                                                    ((IData)(0x20U) 
                                                     - 
                                                     (0x1fU 
                                                      & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))))) 
                                                  | (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[
                                                     (3U 
                                                      & (VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U) 
                                                         >> 5U))] 
                                                     >> 
                                                     (0x1fU 
                                                      & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued), 3U))))));
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x19U];
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift 
                        = (0x3fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                           [0x1aU]);
                }
            }
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qdone) {
                __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected)));
                if (((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase)) 
                     & (2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0U]))) {
                    __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult;
                    __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 
                        = (0xfU & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected));
                    __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0 = 1U;
                } else {
                    VL_ASSIGNSEL_WI(128, 8, (0x7fU 
                                             & VL_SHIFTL_III(7,32,32, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected), 3U)), __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo, 
                                    ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase))
                                      ? ([&]() {
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v 
                                        = ((((QData)((IData)(
                                                             (- (IData)(
                                                                        (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first
                                                                         [
                                                                         (0xfU 
                                                                          & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected))] 
                                                                         >> 0x1fU))))) 
                                             << 0x20U) 
                                            | (QData)((IData)(
                                                              vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first
                                                              [
                                                              (0xfU 
                                                               & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected))]))) 
                                           + (((QData)((IData)(
                                                               (- (IData)(
                                                                          (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                                                                           >> 0x1fU))))) 
                                               << 0x20U) 
                                              | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult))));
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__Vfuncout 
                                        = (0xffU & 
                                           (VL_LTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v, 
                                                       VL_EXTENDS_QI(64,32, 
                                                                     vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                     [0x15U]))
                                             ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0x15U]
                                             : (VL_GTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v, 
                                                           VL_EXTENDS_QI(64,32, 
                                                                         vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                         [0x16U]))
                                                 ? 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0x16U]
                                                 : (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__v))));
                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__24__Vfuncout))
                                      : ([&]() {
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v 
                                        = (((QData)((IData)(
                                                            (- (IData)(
                                                                       (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                                                                        >> 0x1fU))))) 
                                            << 0x20U) 
                                           | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult)));
                                    __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__Vfuncout 
                                        = (0xffU & 
                                           (VL_LTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v, 
                                                       VL_EXTENDS_QI(64,32, 
                                                                     vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                     [0x15U]))
                                             ? vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                            [0x15U]
                                             : (VL_GTS_IQQ(64, __Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v, 
                                                           VL_EXTENDS_QI(64,32, 
                                                                         vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                                         [0x16U]))
                                                 ? 
                                                vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                                [0x16U]
                                                 : (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__v))));
                                }(), (IData)(__Vfunc_l06_joint_top__DOT__soc__DOT__accel__DOT__clamp__25__Vfuncout))));
                }
                if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected)) 
                     == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount))) {
                    if (((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase)) 
                         & (2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0U]))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase = 2U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1cU;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1eU;
                    }
                }
            }
        } else if ((0x1eU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr 
                = (0x3ffffffU & ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase))
                                  ? ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [3U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_offset) 
                                     + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob))
                                  : (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                     [3U] + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx)));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[0U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[1U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[2U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[3U] 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U];
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_mask 
                = (0xffffU & ((0x1ffffU & ((IData)(1U) 
                                           << (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount))) 
                              - (IData)(1U)));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 3U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 1U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x1fU;
        } else if ((0x1fU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done) {
                if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase))) {
                    if (((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
                          + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount)) 
                         < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements)) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
                            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
                               + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount));
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x18U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x11U;
                    }
                } else if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)) 
                            < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xcU])) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x 
                        = (0xffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 7U;
                } else if ((((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y)) 
                            < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xbU])) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y 
                        = (0xffU & ((IData)(1U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y)));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 7U;
                } else if ((((IData)(0x10U) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                            < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xdU])) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob 
                        = (0x7ffU & ((IData)(0x10U) 
                                     + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)));
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes 
                        = ((0x10U > ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                      [0xdU] - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                                     - (IData)(0x10U)))
                            ? (0x1fU & ((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                         [0xdU] - (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob)) 
                                        - (IData)(0x10U)))
                            : 0x10U);
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 2U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x11U;
                }
            }
        } else if ((0x17U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__finished = 1U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0U;
        } else {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 7U;
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
        }
        if (((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we) 
               & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_busy))) 
              & (0x10U <= (0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                    >> 2U)))) & (0x2aU 
                                                 >= 
                                                 (0x3fU 
                                                  & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                     >> 2U))))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____Vlvbound_h4c58702b__0 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata;
            if (VL_LIKELY(((0x1aU >= (0x1fU & ((0x3fU 
                                                & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                                   >> 2U)) 
                                               - (IData)(0x10U))))))) {
                __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____Vlvbound_h4c58702b__0;
                __VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 
                    = (0x1fU & ((0x3fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                          >> 2U)) - (IData)(0x10U)));
                __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0 = 1U;
            }
        }
        if ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_busy) 
              & (0x17U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state))) 
             & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault) 
                | (0xb2d05e00U <= vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ticks)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault)
                    ? 4U : 5U);
            __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0x17U;
        }
    } else {
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_tag = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_vector[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_mask = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_pixel = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_plane = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_plane = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_plane = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms = 0U;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v1 = 1U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__finished = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__error_code = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_req = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_op = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_addr = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_byte = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_value = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[3U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U] = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__inputs[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__scalar = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalid = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qvalue = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmult = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qshift = 0U;
        __VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v1 = 1U;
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
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier 
        = __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__qualifier;
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__state 
        = __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__state;
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer 
        = __Vdly__l06_joint_top__DOT__link__DOT__byte_rx__DOT__timer;
    vlSelfRef.l06_joint_top__DOT__link__DOT__accept 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pending)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__receive_enabled));
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid 
        = __Vdly__l06_joint_top__DOT__link__DOT__byte_valid;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_req 
        = __Vdly__l06_joint_top__DOT__soc__DOT__maint_req;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__timer 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__timer;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[4U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[4U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[5U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[5U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[6U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[6U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[7U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__dirty[7U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__mi;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ws 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__ws;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[4U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[4U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[5U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[5U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[6U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[6U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[7U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__live[7U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_done 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache_done;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__tag[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__tag__v0;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error 
        = __Vdly__l06_joint_top__DOT__soc__DOT__arbiter__DOT__returned_error;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__state;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cache__DOT__saved;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_done;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__idx 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__idx;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__valid_lanes;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_elements;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__elements 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__elements;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_line[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__weight_left;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__param_sel;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_cache[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__low_line[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qmode 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__qmode;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__phase 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__phase;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vcount 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vcount;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__store_byte;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__va[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vb[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__issued 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__issued;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__collected 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__collected;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__vo[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kernel_terms;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kx;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__read_valid;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__depthwise;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ky 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ky;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ci 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ci;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__is_inside;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[0U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[1U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[2U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U] 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result[3U];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ob;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__input_address;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__wi 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__wi;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ki 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ki;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__x;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__y;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__kterms;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__lane;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ticks 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__ticks;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mac_count;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__state;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__bias__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__mult__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__shifts__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__first__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0U] = 0U;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[1U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v1;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[2U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v2;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[3U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v3;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[4U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v4;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[5U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v5;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[6U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v6;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[7U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v7;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[8U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v8;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[9U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v9;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xaU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v10;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xbU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v11;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xcU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v12;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xdU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v13;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xeU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v14;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xfU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v15;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v16;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[1U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v17;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[2U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v18;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[3U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v19;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[4U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v20;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[5U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v21;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[6U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v22;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[7U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v23;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[8U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v24;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[9U] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v25;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xaU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v26;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xbU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v27;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xcU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v28;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xdU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v29;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xeU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v30;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xfU] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__acc__v31;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[__VdlyDim0__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0] 
            = __VdlyVal__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v0;
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__accel__DOT__cfg__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mult[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__shifts[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__first[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__acc[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[1U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[2U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[3U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[4U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[5U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[6U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[7U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[8U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[9U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xaU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xbU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xcU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xdU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xeU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0xfU] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x10U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x11U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x12U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x13U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x14U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x15U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x16U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x17U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x18U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x19U] = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg[0x1aU] = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_fault 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__pending)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_fault));
    vlSelfRef.l06_joint_top__DOT__link__DOT____Vcellinp__frame_rx__I_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_valid) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__accept));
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
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_sync 
        = ((IData)(vlSelfRef.resetn) && (IData)(vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_meta));
    vlSelfRef.l06_joint_top__DOT__link__DOT__return_uart__DOT__rx1 = 1U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[0U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[1U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[2U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_in[3U] 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__wd;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__si 
        = (0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                    >> 4U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__hit 
        = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__live[
            (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                   >> 9U))] >> (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                         >> 4U))) & 
           (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__tag
            [(0xffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                       >> 4U))] == (0x3fffU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                               >> 0xcU))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q0 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0
        [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q1 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1
        [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q2 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2
        [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri];
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__q3 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3
        [vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri];
    if ((1U & ((~ (IData)(vlSelfRef.resetn)) | (IData)(vlSelfRef.trap)))) {
        if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 0U;
        }
        if ((1U & ((~ (IData)(vlSelfRef.resetn)) | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__ready)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__valid = 0U;
        }
    } else {
        if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read) 
             | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb) 
                   & (- (IData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write))));
        }
        if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) {
            if ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch) 
                  | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst)) 
                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__valid = 1U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 1U;
            }
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__valid = 1U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 2U;
            }
        } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__valid = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state 
                    = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                        | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata))
                        ? 0U : 3U);
            }
        } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__valid = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 0U;
            }
        } else if ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) {
            if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state = 0U;
            }
        }
    }
    VL_SHIFTR_WWI(128,128,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4, vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_result, 
                  VL_SHIFTL_III(32,32,32, (0xfU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_address), 3U));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__next_input_address 
        = ((IData)(1U) + vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__input_address);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__weight_offset 
        = (0xffffffU & ((0xfffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ob) 
                                   + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__lane))) 
                        * (0xfffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_busy 
        = (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__state));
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
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__ix 
        = (0x7ffU & ((((2U == vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x11U]) ? ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x) 
                                    << 1U) : (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x)) 
                      + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kx)) 
                     - (7U & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                        [0x13U])));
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
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__output_offset 
        = (0x7ffffffU & ((0xffffU & (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__y) 
                                      * (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                                         [0xcU])) + (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__x))) 
                         * (0x7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__cfg
                            [0xdU])));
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
    if ((1U & (~ ((~ (IData)(vlSelfRef.resetn)) | (IData)(vlSelfRef.trap))))) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata 
                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata;
        }
        if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read) 
             | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch) 
                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst))
                    ? (0xfffffffcU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__next_pc)
                    : (0xfffffffcU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1));
        }
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ram_we = 0U;
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0] 
            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0]) 
               | (IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v0));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1] 
            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v1) 
                  << 8U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2] 
            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v2) 
                  << 0x10U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3] 
            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d0
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d0__v3) 
                  << 0x18U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0] 
            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0]) 
               | (IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v0));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1] 
            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v1) 
                  << 8U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2] 
            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v2) 
                  << 0x10U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3] 
            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d1
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d1__v3) 
                  << 0x18U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0] 
            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0]) 
               | (IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v0));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1] 
            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v1) 
                  << 8U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2] 
            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v2) 
                  << 0x10U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3] 
            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d2
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d2__v3) 
                  << 0x18U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0] 
            = ((0xffffff00U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0]) 
               | (IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v0));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1] 
            = ((0xffff00ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v1) 
                  << 8U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2] 
            = ((0xff00ffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v2) 
                  << 0x10U));
    }
    if (__VdlySet__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3[__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3] 
            = ((0xffffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__d3
                [__VdlyDim0__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3]) 
               | ((IData)(__VdlyVal__l06_joint_top__DOT__soc__DOT__cache__DOT__d3__v3) 
                  << 0x18U));
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__ready = 
        ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_ready) 
         | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_ready));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state;
    l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed 
        = (((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U] 
                                        >> 0x1fU))))) 
            << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT____VdfgRegularize_h385a5af8_0_4[0U])));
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
    vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__req_meta 
        = ((IData)(vlSelfRef.resetn) && (IData)(vlSelfRef.link_req));
    l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid) 
           & (IData)(vlSelfRef.resetn));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__bias_bound 
        = ((VL_GTS_IQQ(64, 0ULL, l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed)
             ? (- l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed)
             : l06_joint_top__DOT__soc__DOT__accel__DOT__read_signed) 
           + VL_SHIFTL_QQI(64,64,32, (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__kterms)), 0xeU));
    if (vlSelfRef.resetn) {
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_sync 
            = vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_meta;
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
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v1) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qdone = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                = ((0x7fffffffULL < vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted)
                    ? ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative)
                        ? 0x80000000U : 0x7fffffffU)
                    : vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__restored);
        } else {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qdone = 0U;
        }
    } else {
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_sync = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qdone = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_sum 
        = ((((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first 
                                         >> 0x1fU))))) 
             << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__add_first))) 
           + (((QData)((IData)((- (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult 
                                           >> 0x1fU))))) 
               << 0x20U) | (QData)((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__qresult))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__ri 
        = (0xffU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__maint_busy)
                     ? (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__mi)
                     : ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__state))
                         ? (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                            >> 4U) : (vlSelfRef.l06_joint_top__DOT__soc__DOT__cache__DOT__saved 
                                      >> 4U))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid) 
           & (4U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                     >> 0x1aU)));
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
    vlSelfRef.trap = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out = 0U;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rinst = 0U;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rdata = 0U;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_wdata = 0U;
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done));
    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger = 0U;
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
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_meta 
            = vlSelfRef.link_data;
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v1 = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative 
                = (1U & (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
                                 >> 0x3fU)));
            __Vtemp_56[0U] = (IData)(((1U & (IData)(
                                                    (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
                                                     >> 0x3fU)))
                                       ? (1ULL + (~ vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product))
                                       : vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product));
            __Vtemp_56[1U] = (IData)((((1U & (IData)(
                                                     (vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
                                                      >> 0x3fU)))
                                        ? (1ULL + (~ vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product))
                                        : vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product) 
                                      >> 0x20U));
            __Vtemp_56[2U] = 0U;
            __Vtemp_57[0U] = 1U;
            __Vtemp_57[1U] = 0U;
            __Vtemp_57[2U] = 0U;
            VL_SHIFTL_WWI(65,65,6, __Vtemp_58, __Vtemp_57, 
                          (0x3fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0) 
                                    - (IData)(1U))));
            if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0))) {
                __Vtemp_61[0U] = __Vtemp_58[0U];
                __Vtemp_61[1U] = __Vtemp_58[1U];
                __Vtemp_61[2U] = __Vtemp_58[2U];
            } else {
                __Vtemp_61[0U] = 0U;
                __Vtemp_61[1U] = 0U;
                __Vtemp_61[2U] = 0U;
            }
            VL_ADD_W(3, __Vtemp_62, __Vtemp_56, __Vtemp_61);
            __Vtemp_63[0U] = __Vtemp_62[0U];
            __Vtemp_63[1U] = __Vtemp_62[1U];
            __Vtemp_63[2U] = (1U & __Vtemp_62[2U]);
            VL_SHIFTR_WWI(65,65,6, __Vtemp_64, __Vtemp_63, (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0));
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted 
                = (((QData)((IData)(__Vtemp_64[1U])) 
                    << 0x20U) | (QData)((IData)(__Vtemp_64[0U])));
        } else {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v1 = 0U;
        }
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle 
            = (1ULL + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle);
        if (((((((((0x80U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state)) 
                   | (0x40U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
                  | (0x20U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
                 | (0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
                | (8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
               | (4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
              | (2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) 
             | (1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state)))) {
            if ((0x80U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                vlSelfRef.trap = 1U;
            } else if ((0x40U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                    = (1U & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger)) 
                             & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__do_waitirq))));
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh = 0U;
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rd;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_compr 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc;
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc 
                        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store)
                            ? (0xfffffffeU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu)
                                               ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_q
                                               : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out))
                            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc);
                }
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch = 0U;
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr 
                        = (1ULL + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr);
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc 
                        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc 
                           + ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr)
                               ? 2U : 4U));
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc 
                            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc 
                               + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j);
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch = 1U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch 
                            = (1U & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr)) 
                                     & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr))));
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x20U;
                    }
                }
            } else if ((0x20U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 = 0U;
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 = 0U;
                if ((((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap) 
                      | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_rdcycle_rdcycleh_rdinstr_rdinstrh)) 
                     | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal))) {
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
                            = (0x1fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2);
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2;
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_ready) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd;
                            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout) 
                                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ecall_ebreak))) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0U;
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x80U;
                        }
                    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_rdcycle_rdcycleh_rdinstr_rdinstrh) {
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle);
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle 
                                           >> 0x20U));
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr);
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = (IData)((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr 
                                           >> 0x20U));
                        }
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui)
                                ? 0U : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc);
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 8U;
                    } else {
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__timer;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__timer 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1;
                    }
                } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
                            & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap)))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_jalr_addi_slti_sltiu_xori_ori_andi) 
                            || (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slli_srli_srai))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slli_srli_srai)
                            ? (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2)
                            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm);
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 8U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
                        = (0x1fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2);
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 2U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                    } else {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 8U;
                    }
                }
            } else if ((0x10U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
                    = (0x1fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2);
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                    = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2;
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_trap) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 1U;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_ready) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd;
                        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ecall_ebreak))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x80U;
                    }
                } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 2U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
                } else {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 8U;
                }
            } else if ((8U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
                       + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm);
                if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd = 0U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0;
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                    }
                    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_0) {
                        l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rinst = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger = 0U;
                    }
                } else {
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
                    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu = 1U;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                }
            } else if ((4U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
                if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh))) {
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
                        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                } else if ((4U <= (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh))) {
                    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli) 
                         | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTL_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 4U);
                    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 4U);
                    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTRS_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 4U);
                    }
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
                        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh) 
                                    - (IData)(4U)));
                } else {
                    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli) 
                         | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTL_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 1U);
                    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTR_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 1U);
                    } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = VL_SHIFTRS_III(32,32,32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, 1U);
                    }
                    __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
                        = (0x1fU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh) 
                                    - (IData)(1U)));
                }
            } else if ((2U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
                if ((1U & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch)) 
                           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done)))) {
                    if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata)))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                               + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm);
                        l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_wdata = 1U;
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sb) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 2U;
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sh) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 1U;
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sw) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 0U;
                        }
                    }
                    if (((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch)) 
                         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger = 1U;
                    }
                }
            } else {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
                if ((1U & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch)) 
                           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done)))) {
                    if (((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch)) 
                         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
                        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word;
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = VL_EXTENDS_II(32,16, 
                                                (0xffffU 
                                                 & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word));
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
                                = VL_EXTENDS_II(32,8, 
                                                (0xffU 
                                                 & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word));
                        }
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger = 1U;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
                    }
                    if ((1U & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata)))) {
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                            = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
                               + vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm);
                        l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rdata = 1U;
                        if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lb) 
                             | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lbu))) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 2U;
                        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lh) 
                                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lhu))) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 1U;
                        } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lw) {
                            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize = 0U;
                        }
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lbu_lhu_lw;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lh;
                        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb 
                            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lb;
                    }
                }
            }
        }
    } else {
        vlSelfRef.l06_joint_top__DOT__link__DOT__byte_rx__DOT__data_meta = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v1 = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__negative = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__magnitude_shifted = 0ULL;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle = 0ULL;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr = 0ULL;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__timer = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_rd = 2U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out = 0x8000U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x40U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store = 1U;
    }
    if (((IData)(vlSelfRef.resetn) & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata) 
                                      | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata)))) {
        if (((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize)) 
             & (0U != (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x80U;
        }
        if (((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize)) 
             & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x80U;
        }
    }
    if ((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst)) 
         & (0U != (3U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc)))) {
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state = 0x80U;
    }
    if ((1U & ((~ (IData)(vlSelfRef.resetn)) | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done)))) {
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch = 0U;
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata = 0U;
    }
    if (l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rinst) {
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst = 1U;
    }
    if (l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_rdata) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata = 1U;
    }
    if (l06_joint_top__DOT__soc__DOT__cpu__DOT__set_mem_do_wdata) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata = 1U;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__current_pc = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold)) 
           & ((IData)(l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0) 
              & ((0x200001U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                >> 8U)) & (0xfU == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__v0;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__product;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0 
        = __Vdly__l06_joint_top__DOT__soc__DOT__accel__DOT__quant__DOT__s0;
    vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3 
        = ((IData)(l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_0) 
           & ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_valid)) 
              & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__local_hold))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_sh;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_cycle;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lu;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lh;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_is_lb;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__count_instr;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs1 
        = ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
           [vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs1]
            : 0U);
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_ready 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready) 
           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr = 0U;
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_ready) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_rd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wr;
    } else if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_ready) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_rd 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_rd;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_int_wr 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wr;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1;
    vlSelfRef.cnn_start = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel_we) 
                           & (IData)(((4U == (0xfcU 
                                              & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)) 
                                      & (1U == vlSelfRef.l06_joint_top__DOT__soc__DOT__wdata))));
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
    l06_joint_top__DOT__ev = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT____VdfgRegularize_h4f9984aa_0_3) 
                              & (0x100001U == (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                               >> 9U)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__do_waitirq = 0U;
    vlSelfRef.pc = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_write 
        = ((IData)(vlSelfRef.resetn) & ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
                                        & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 0U;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__next_pc 
        = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) 
            & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store))
            ? (0xfffffffeU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out)
            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_next_pc);
    vlSelfRef.fault = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cache_fault) 
                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__address_fault) 
                          | ((IData)(vlSelfRef.trap) 
                             | (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__fatal) 
                                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__accel__DOT__mem_fault)) 
                                | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__arbiter_fault)))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_q 
        = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out;
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_eq 
        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
           == vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_lts 
        = VL_LTS_III(32, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1, vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_ltu 
        = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1 
           < vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2);
    if ((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid)) 
         & (~ ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait) 
               | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wait))))) {
        if ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter))) {
            __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter 
                = (0xfU & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter) 
                           - (IData)(1U)));
        }
    } else {
        __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter = 0xfU;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout 
        = (1U & (~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lbu_lhu_lw 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lbu) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lhu) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lw)));
    vlSelfRef.l06_joint_top__DOT____Vcellinp__spi__select 
        = ((IData)(l06_joint_top__DOT__ev) & (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
                                              >> 8U));
    vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select 
        = ((~ (vlSelfRef.l06_joint_top__DOT__soc__DOT__addr 
               >> 8U)) & (IData)(l06_joint_top__DOT__ev));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout_counter;
    vlSelfRef.l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0 
        = ((IData)(vlSelfRef.l06_joint_top__DOT____Vcellinp__link__select) 
           & (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__wstrb)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata = 0U;
    if ((0x40U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpu_state))) {
        if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata 
                = (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_pc 
                   + ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_compr)
                       ? 2U : 4U));
        } else if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_store) 
                    & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_branch)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_write = 1U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_wrdata 
                = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__latched_stalu)
                    ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__alu_out_q
                    : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_out);
        }
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rd 
            = (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                        >> 7U));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2 
            = (0x1fU & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                        >> 0x14U));
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs_rs2 
        = ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2))
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__cpuregs
           [vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_rs2]
            : 0U);
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) 
         & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ecall_ebreak 
            = (((0x73U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)) 
                & (~ (0U != (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                             >> 0x15U)))) & (~ (0U 
                                                != 
                                                (0x1fffU 
                                                 & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                    >> 7U)))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle 
            = ((IData)((0xc0002073U == (0xfffff07fU 
                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))) 
               | (IData)((0xc0102073U == (0xfffff07fU 
                                          & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh 
            = ((IData)((0xc8002073U == (0xfffff07fU 
                                        & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))) 
               | (IData)((0xc8102073U == (0xfffff07fU 
                                          & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr 
            = (IData)((0xc0202073U == (0xfffff07fU 
                                       & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh 
            = (IData)((0xc8202073U == (0xfffff07fU 
                                       & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_rdcycle_rdcycleh_rdinstr_rdinstrh 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycle) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdcycleh) 
              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstr) 
                 | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_rdinstrh))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait 
        = (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div) 
            | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu) 
               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem) 
                  | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu)))) 
           & (IData)(vlSelfRef.resetn));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_mul_wait 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mul) 
           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal_jalr_addi_add_sub 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc) 
              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal) 
                 | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr) 
                    | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_addi) 
                       | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_add) 
                          | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub)))))));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slti_blt_slt 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_blt) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sltiu_bltu_sltu 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bltu) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_compare 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti) 
              | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt) 
                 | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu) 
                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu)))));
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) 
         & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_beq 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bne 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0x1000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_blt 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0x4000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bge 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0x5000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bltu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0x6000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bgeu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu) 
               & (0x7000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lb 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
               & (0U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lh 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
               & (0x1000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lw 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
               & (0x2000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lbu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
               & (0x4000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lhu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
               & (0x5000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sb 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw) 
               & (0U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sh 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw) 
               & (0x1000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sw 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw) 
               & (0x2000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_addi 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x2000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x3000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xori 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x4000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ori 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x6000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_andi 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x7000U == (0x7000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slli 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x1000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srli 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x5000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srai 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & (0x40005000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_slli_srli_srai 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
               & ((IData)((0x1000U == (0xfe007000U 
                                       & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))) 
                  | ((IData)((0x5000U == (0xfe007000U 
                                          & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))) 
                     | (IData)((0x40005000U == (0xfe007000U 
                                                & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q))))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_jalr_addi_slti_sltiu_xori_ori_andi 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr) 
               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm) 
                  & ((0U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                   >> 0xcU))) | ((2U 
                                                  == 
                                                  (7U 
                                                   & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                      >> 0xcU))) 
                                                 | ((3U 
                                                     == 
                                                     (7U 
                                                      & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                         >> 0xcU))) 
                                                    | ((4U 
                                                        == 
                                                        (7U 
                                                         & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                            >> 0xcU))) 
                                                       | ((6U 
                                                           == 
                                                           (7U 
                                                            & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                               >> 0xcU))) 
                                                          | (7U 
                                                             == 
                                                             (7U 
                                                              & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                                 >> 0xcU))))))))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lui_auipc_jal_jalr_addi_add_sub = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_compare = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal)
                ? vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j
                : (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui) 
                    | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc))
                    ? VL_SHIFTL_III(32,32,32, (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                               >> 0xcU), 0xcU)
                    : (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr) 
                        | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu) 
                           | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm)))
                        ? VL_EXTENDS_II(32,12, (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                >> 0x14U))
                        : ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu)
                            ? VL_EXTENDS_II(32,13, 
                                            (((0x1000U 
                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                  >> 0x13U)) 
                                              | (0x800U 
                                                 & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                    << 4U))) 
                                             | ((0x7e0U 
                                                 & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                    >> 0x14U)) 
                                                | (0x1eU 
                                                   & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                      >> 7U)))))
                            : ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw)
                                ? VL_EXTENDS_II(32,12, 
                                                ((0xfe0U 
                                                  & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                     >> 0x14U)) 
                                                 | (0x1fU 
                                                    & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
                                                       >> 7U))))
                                : 0U)))));
    }
    if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_timeout = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_compare = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_beq = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bne = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_blt = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bge = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bltu = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_bgeu = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_addi = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slti = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltiu = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xori = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_ori = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_andi = 0U;
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__compressed_instr = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_imm 
            = (0x13U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_lb_lh_lw_lbu_lhu 
            = (3U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_sb_sh_sw 
            = (0x23U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j 
            = ((0xfffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j) 
               | (0xfff00000U & VL_EXTENDS_II(32,21, 
                                              (0x1ffffeU 
                                               & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                                                  >> 0xbU)))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j 
            = ((0xfffff801U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j) 
               | (0x7feU & (VL_EXTENDS_II(32,21, (0x1ffffeU 
                                                  & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                                                     >> 0xbU))) 
                            >> 9U)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j 
            = ((0xfffff7ffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j) 
               | (0x800U & (VL_EXTENDS_II(32,21, (0x1ffffeU 
                                                  & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                                                     >> 0xbU))) 
                            << 2U)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j 
            = ((0xfff00fffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j) 
               | (0xff000U & (VL_EXTENDS_II(32,21, 
                                            (0x1ffffeU 
                                             & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                                                >> 0xbU))) 
                              << 0xbU)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j 
            = ((0xfffffffeU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoded_imm_j) 
               | (1U & VL_EXTENDS_II(1,21, (0x1ffffeU 
                                            & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
                                               >> 0xbU)))));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_auipc 
            = (0x17U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_lui 
            = (0x37U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jal 
            = (0x6fU == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_jalr 
            = (IData)((0x67U == (0x707fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu 
            = (0x63U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
    }
    if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_beq_bne_blt_bge_bltu_bgeu = 0U;
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) 
         & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_add 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x40000000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x1000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x2000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x3000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xor 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x4000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x5000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x40005000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_or 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x6000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_and 
            = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg) 
               & (0x7000U == (0xfe007000U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q)));
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
         & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__is_alu_reg_reg 
            = (0x33U == (0x7fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched));
    }
    if ((1U & (~ (IData)(vlSelfRef.resetn)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_add = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sub = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sll = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_slt = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sltu = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_xor = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_srl = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_sra = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_or = 0U;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__instr_and = 0U;
    }
    vlSelfRef.l06_joint_top__DOT__link__DOT__tx_write 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__link__DOT____VdfgRegularize_ha916875f_0_0) 
           & (0x1cU == (0xffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__addr)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_remu;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_divu;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_div;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__instr_rem;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_any_mulh 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulh) 
           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhsu) 
              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mulhu)));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__start 
        = ((~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk2__DOT__pcpi_div__DOT__pcpi_wait_q)) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_div_wait));
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mul = 0U;
    if ((((IData)(vlSelfRef.resetn) & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid)) 
         & (0x2000033U == (0xfe00007fU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn)))) {
        if ((0U == (7U & (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
                          >> 0xcU)))) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__genblk1__DOT__pcpi_mul__DOT__instr_mul = 1U;
        }
    }
    if (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger) 
         & (~ (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger)))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_insn 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__pcpi_valid;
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
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_pseudo_trigger;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__decoder_trigger;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst 
        = __Vdly__l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst;
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_read 
        = ((IData)(vlSelfRef.resetn) & ((~ (0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state))) 
                                        & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                                           | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_prefetch) 
                                              | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata)))));
    if (vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata;
    }
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__ready) 
           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__valid));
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
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_latched 
        = ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer)
            ? vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata
            : vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_q);
    if ((0U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb = 0xfU;
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
            = vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata;
    } else if ((1U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_wordsize))) {
        vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wdata 
            = ((vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2 
                << 0x10U) | (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op2));
        if ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)) {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb = 0xcU;
            if ((2U & vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__reg_op1)) {
                vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
                    = (vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata 
                       >> 0x10U);
            }
        } else {
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_la_wstrb = 3U;
            vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_rdata_word 
                = (0xffffU & vlSelfRef.l06_joint_top__DOT__soc__DOT__rdata);
        }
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
    vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_done 
        = ((IData)(vlSelfRef.resetn) & (((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_xfer) 
                                         & ((0U != (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                                            & ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst) 
                                               | ((IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rdata) 
                                                  | (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_wdata))))) 
                                        | ((3U == (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_state)) 
                                           & (IData)(vlSelfRef.l06_joint_top__DOT__soc__DOT__cpu__DOT__mem_do_rinst))));
}
