# Run via scripts/build-key-led.ps1. Source files remain in this working copy;
# generated projects, reports and bitstreams go into a fresh output directory.
if {[catch {
    set source_dir [file dirname [file normalize [info script]]]
    if {![info exists ::env(KEY_LED_BUILD_DIR)]} {
        error "Use scripts/build-key-led.ps1 to provide KEY_LED_BUILD_DIR"
    }
    set build_dir [file normalize $::env(KEY_LED_BUILD_DIR)]
    create_project -name key_led -dir $build_dir -pn GW2A-LV55PG484C8/I7 -device_version C
    set_device -device_version C GW2A-LV55PG484C8/I7
    add_file -type verilog [file join $source_dir src key_filter.v]
    add_file -type verilog [file join $source_dir src led_ctrl.v]
    add_file -type cst [file join $source_dir src key_led.cst]
    add_file -type sdc [file join $source_dir src key_led.sdc]
    set_option -synthesis_tool gowinsynthesis
    set_option -top_module led_ctrl
    set_option -output_base_name key_led
    set_option -verilog_std v2001
    set_option -global_freq 50
    # Original CST uses T20 (key3), an SSPI configuration pin, as GPIO.
    # Required for this offline reference layout; verify board boot mode later.
    set_option -use_sspi_as_gpio 1
    run all
    puts "KEY_LED_BUILD_SUCCESS"
} message]} {
    puts stderr "KEY_LED_BUILD_FAILED: $message"
    exit 1
}
exit 0
