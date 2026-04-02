extends Control

@onready var input: LineEdit = $MarginContainer/GridContainer/GridContainer/LineEdit
@onready var output: Label = $MarginContainer/GridContainer/Label

func _ready():
	input.call_deferred("grab_focus")

func _on_line_edit_text_submitted(newText: String) -> void:
	output.text = output.text + "\n" + newText
	input.text = ""
	get_tree().root.gui_release_focus()
	input.call_deferred("grab_focus")
	var response = await talkToAI(newText)
	output.text = output.text + "\n" + response

func talkToAI(message: String) -> String:
	var openRouterApiKey = Utils.readFile("~/.openrouter")

	var response = await Utils.http(self , "https://openrouter.ai/api/v1/chat/completions", {
		"headers": PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + openRouterApiKey
	]),
		"method": HTTPClient.METHOD_POST,
		"body": JSON.stringify({
		"model": "openrouter/auto:free",
		"messages": [
			{
				"role": "user",
				"content": message
			}
		]
	})
	})

	var response_data = Utils.parseJson(response["body"])
	if response_data.has("choices") and response_data["choices"].size() > 0:
		var ai_response = response_data["choices"][0]["message"]["content"]
		return ai_response
	else:
		return "[Error: Unexpected response format]"
