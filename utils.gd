class_name Utils
extends RefCounted

static func readFile(path: String) -> String:
	var file_path = path.replace("~", OS.get_environment("HOME"))
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_line().strip_edges()

static func parseJson(json_string: String):
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result == OK:
		return json.get_data()
	else:
		return null

static func http(caller: Node, url: String, options: Dictionary = {}) -> Dictionary:
	var http_request = HTTPRequest.new()
	caller.add_child(http_request)
	
	var headers = options.get("headers", PackedStringArray())
	var method = options.get("method", HTTPClient.METHOD_GET)
	var body = options.get("body", "")
	
	var error = http_request.request(url, headers, method, body)
	if error != OK:
		http_request.queue_free()
		push_error("An error occurred in the HTTP request.")
		return {"success": false, "error_code": error, "body": ""}

	# request_completed returns an Array: [result, response_code, headers, body]
	var response = await http_request.request_completed
	
	var response_code: int = response[1]
	var response_body: PackedByteArray = response[3]
	
	http_request.queue_free()
	
	var is_success = (response_code >= 200 and response_code < 300)
	
	return {
		"success": is_success,
		"code": response_code,
		"body": response_body.get_string_from_utf8()
	}
