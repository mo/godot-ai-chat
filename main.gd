extends Control

func _on_line_edit_text_submitted(newText: String) -> void:
	var input = $MarginContainer/GridContainer/GridContainer/LineEdit
	var output = $MarginContainer/GridContainer/Label
	output.text = output.text + "\n" + newText
	input.text = ""
	input.grab_focus()
	
