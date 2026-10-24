foreach cmd {set_max_delay set_max_skew reset_path set_false_path get_regs} {
puts "HELP_BEGIN $cmd"
catch {help $cmd} msg
puts $msg
puts "HELP_END $cmd"
}
