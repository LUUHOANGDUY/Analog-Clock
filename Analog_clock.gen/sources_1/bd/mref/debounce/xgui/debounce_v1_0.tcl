# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Page
  set Page_0 [ipgui::add_page $IPINST -name "Page 0"]
  ipgui::add_param $IPINST -name "DEB_MAX" -parent ${Page_0}
  ipgui::add_param $IPINST -name "HOLD_DELAY" -parent ${Page_0}
  ipgui::add_param $IPINST -name "REPEAT_RATE" -parent ${Page_0}


}

proc update_PARAM_VALUE.DEB_MAX { PARAM_VALUE.DEB_MAX } {
	# Procedure called to update DEB_MAX when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.DEB_MAX { PARAM_VALUE.DEB_MAX } {
	# Procedure called to validate DEB_MAX
	return true
}

proc update_PARAM_VALUE.HOLD_DELAY { PARAM_VALUE.HOLD_DELAY } {
	# Procedure called to update HOLD_DELAY when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.HOLD_DELAY { PARAM_VALUE.HOLD_DELAY } {
	# Procedure called to validate HOLD_DELAY
	return true
}

proc update_PARAM_VALUE.REPEAT_RATE { PARAM_VALUE.REPEAT_RATE } {
	# Procedure called to update REPEAT_RATE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.REPEAT_RATE { PARAM_VALUE.REPEAT_RATE } {
	# Procedure called to validate REPEAT_RATE
	return true
}


proc update_MODELPARAM_VALUE.DEB_MAX { MODELPARAM_VALUE.DEB_MAX PARAM_VALUE.DEB_MAX } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.DEB_MAX}] ${MODELPARAM_VALUE.DEB_MAX}
}

proc update_MODELPARAM_VALUE.HOLD_DELAY { MODELPARAM_VALUE.HOLD_DELAY PARAM_VALUE.HOLD_DELAY } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.HOLD_DELAY}] ${MODELPARAM_VALUE.HOLD_DELAY}
}

proc update_MODELPARAM_VALUE.REPEAT_RATE { MODELPARAM_VALUE.REPEAT_RATE PARAM_VALUE.REPEAT_RATE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.REPEAT_RATE}] ${MODELPARAM_VALUE.REPEAT_RATE}
}

