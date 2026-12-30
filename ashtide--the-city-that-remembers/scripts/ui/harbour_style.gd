extends RefCounted

const GOLD := Color("f4c588")
const PAPER := Color("edf1ef")
const MIST := Color("abc4c8")


static func plate(color := Color("08151cf2"), edge := 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_width_left = edge
	box.border_color = GOLD
	return box


static func action(button: Button, height := 38) -> void:
	button.custom_minimum_size.y = height
	var plain := plate(Color("20313a91"),0)
	plain.content_margin_left = 16
	plain.content_margin_right = 16
	var hover := plain.duplicate() as StyleBoxFlat
	hover.border_width_left = 3
	hover.bg_color = Color("614d33cf")
	button.add_theme_stylebox_override("normal",plain)
	for state in ["hover","pressed","focus"]:
		button.add_theme_stylebox_override(state,hover)
		button.add_theme_color_override("font_"+state+"_color",GOLD)
	button.add_theme_color_override("font_color",PAPER)
	button.add_theme_font_size_override("font_size",16)


static func dim(parent: Control) -> void:
	var veil := ColorRect.new()
	parent.add_child(veil)
	parent.move_child(veil,0)
	veil.color = Color("010710ab")
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
