extends Node
class_name API

@onready var http = $HTTPRequest

const SUPABASE_URL = "https://rprwbcqgaqjyyjlgckpe.supabase.co"
const API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJwcndiY3FnYXFqeXlqbGdja3BlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM4MTE0OTgsImV4cCI6MjA4OTM4NzQ5OH0.IlGBQaMYt7rOKCnagmhWrEYozjMFfxYHsQvTpknjHHQ"

const LIMIT_TOP := 256.0
const LIMIT_BOTTOM := 356.0

func _ok(data) -> Dictionary:
	return {
		"ok": true,
		"data": data
	}

func _err(code: int, message: String, err_type: String = "") -> Dictionary:
	return {
		"ok": false,
		"code": code,
		"error": err_type,
		"message": message
	}

func _get_headers() -> PackedStringArray:
	return PackedStringArray([
		"Content-Type: application/json",
		"apikey: " + API_KEY,
		"Authorization: Bearer " + API_KEY,
		"Prefer: return=representation"
	])

func _do_request(path: String, method: int, body: String = "") -> Dictionary:
	http.request(SUPABASE_URL + path, _get_headers(), method, body)
	var args = await http.request_completed
	
	var result: int = args[0]
	var code: int = args[1]
	var raw: String = args[3].get_string_from_utf8()
	
	if result != OK:
		var msg := "Request failed"
		match result:
			HTTPRequest.RESULT_TIMEOUT:
				msg = "Connection timeout"
			HTTPRequest.RESULT_CANT_CONNECT:
				msg = "No internet"
			_:
				msg = "Network unstable"
				
		return _err(code, msg, "network_error")
		
	var json = JSON.new()
	var parsed = null
	if json.parse(raw) == OK:
		parsed = json.get_data()

	if code >= 400:
		var err_type := "http_error"

		if parsed is Dictionary and parsed.has("code"):
			match parsed.code:
				"23505":
					err_type = "duplicate"
				_:
					err_type = "db_error"
		elif code == 409:
			err_type = "conflict"

		push_warning("HTTP %d — %s" % [code, raw])
		return _err(code, raw, err_type)

	if parsed == null:
		return _ok([])

	return _ok(parsed if parsed is Array else [parsed])

func add_message(player_name: String, player_bark: String, player_dialogue: String, is_cat: bool) -> Dictionary:
	var body = JSON.stringify({
		"p_player_name": player_name,
		"p_player_bark": player_bark,
		"p_player_dialogue": player_dialogue,
		"p_is_cat": is_cat,
		"p_high_score": GameData.high_score
	})
	return await _do_request(
		"/rest/v1/rpc/insert_message_with_position",
		HTTPClient.METHOD_POST,
		body
	)

func get_all_player_in_limit(root_location: float, limit: float = 5000.0) -> Dictionary:
	var lo = root_location - limit
	var hi = root_location + limit
	
	return await _do_request(
		"/rest/v1/messages?pos_x=gte.%s&pos_x=lte.%s" % [lo, hi],
		HTTPClient.METHOD_GET
	)

func find_player_location(player_name: String) -> Dictionary:
	var encoded_name := player_name.uri_encode()

	return await _do_request(
		"/rest/v1/messages?player_name=eq.%s&select=pos_x&limit=1&order=id.desc" % encoded_name,
		HTTPClient.METHOD_GET
	)
