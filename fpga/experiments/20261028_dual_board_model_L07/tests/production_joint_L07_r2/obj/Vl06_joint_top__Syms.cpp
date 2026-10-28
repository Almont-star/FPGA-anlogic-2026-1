// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vl06_joint_top__pch.h"
#include "Vl06_joint_top.h"
#include "Vl06_joint_top___024root.h"

// FUNCTIONS
Vl06_joint_top__Syms::~Vl06_joint_top__Syms()
{
}

Vl06_joint_top__Syms::Vl06_joint_top__Syms(VerilatedContext* contextp, const char* namep, Vl06_joint_top* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
        // Check resources
        Verilated::stackCheck(4021);
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-9);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
}
