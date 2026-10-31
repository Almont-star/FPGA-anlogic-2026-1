foreach cmd {{get_gui_param -params} {list_cable --help} {connect_cable --help} {download --help}} {
    puts "QUERY=$cmd"
    set rc [catch {eval $cmd} result]
    puts "RC=$rc RESULT=$result"
}
exit
