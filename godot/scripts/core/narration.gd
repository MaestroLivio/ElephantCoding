extends Node

## Narrative voice + subtitles.
## Prefers a recorded CC-BY neural voice pack in res://assets/audio/voice/it/.
## If a clip is missing, optionally uses the operating-system TTS as a
## development fallback. Subtitles are always available.

signal subtitle(text: String, seconds: float)
signal finished

const VOICE_DIR := "res://assets/audio/voice/it/"
var _player: AudioStreamPlayer
var _current_text := ""
var _tts_active := false
var _fallback_warned := false
var _speech_generation := 0


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	add_child(_player)
	_player.finished.connect(_on_finished)
	GameState.settings_changed.connect(_settings_changed)


func speak(line_id: String, text: String, seconds := 6.0) -> void:
	stop()
	_current_text = text
	var enabled := bool(GameState.get_setting("voice", true))
	var subtitle_seconds := seconds
	if enabled:
		var path := VOICE_DIR + line_id + ".ogg"
		if ResourceLoader.exists(path):
			var stream = load(path)
			if stream is AudioStream:
				_player.stream = stream
				_player.volume_db = linear_to_db(clampf(float(GameState.get_setting("volume", 0.9)), 0.0, 1.0))
				_player.play()
				subtitle_seconds = maxf(seconds, stream.get_length())
		elif bool(GameState.get_setting("tts_fallback", false)) and _speak_tts(text):
			subtitle_seconds = maxf(seconds, float(text.length()) * 0.06)
	if bool(GameState.get_setting("subtitles", true)):
		subtitle.emit(text, subtitle_seconds)


func _speak_tts(text: String) -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var voices := DisplayServer.tts_get_voices_for_language("it")
	if voices.is_empty():
		if not _fallback_warned:
			_fallback_warned = true
			push_warning("Nessuna voce TTS italiana disponibile. Verranno mostrati solo i sottotitoli.")
		return false
	_tts_active = true
	DisplayServer.tts_speak(text, voices[0], int(clampf(float(GameState.get_setting("volume", 0.9)), 0.0, 1.0) * 100.0))
	# TTS has no reliable finished callback on every platform: release the flag.
	var generation := _speech_generation
	get_tree().create_timer(maxf(2.0, float(text.length()) * 0.06)).timeout.connect(func():
		if generation == _speech_generation:
			_tts_active = false)
	return true


func stop() -> void:
	_speech_generation += 1
	if _player != null:
		_player.stop()
	if _tts_active and DisplayServer.get_name() != "headless":
		DisplayServer.tts_stop()
	_tts_active = false


func _settings_changed() -> void:
	if not bool(GameState.get_setting("voice", true)):
		stop()
	elif _tts_active and not bool(GameState.get_setting("tts_fallback", false)):
		stop()
	if not bool(GameState.get_setting("subtitles", true)):
		subtitle.emit("", 0.0)


func _on_finished() -> void:
	finished.emit()


func available_voice_lines() -> Array:
	var dir := DirAccess.open(VOICE_DIR)
	if dir == null:
		return []
	var out: Array = []
	for f in dir.get_files():
		if f.ends_with(".ogg"):
			out.append(f.get_basename())
	return out
