extends Node
## Manages music and sound effects.
## Music plays as a shuffled playlist, cycling through all .ogg tracks in audio/music/.
## Victory is only played on demand (level clear) for 5 seconds, then the playlist resumes.

signal track_changed(track_name: String)

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
const MAX_SFX_PLAYERS := 8

# Playlist: stores full res:// paths to .ogg files in audio/music/
var _playlist: Array[String] = []
var _playlist_index: int = 0
var _playlist_active: bool = true
var _playing_victory: bool = false

# Victory cutoff timer
var _victory_timer: Timer = null
const VICTORY_PLAY_DURATION := 5.0

# Track name display label (added to the scene tree as a CanvasLayer)
var _track_label: Label = null
var _track_label_layer: CanvasLayer = null
var _track_label_tween: Tween = null

const MUSIC_DIR := "res://audio/music/"


func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	music_player.finished.connect(_on_music_finished)

	# Victory timer — fires once after VICTORY_PLAY_DURATION seconds
	_victory_timer = Timer.new()
	_victory_timer.one_shot = true
	_victory_timer.timeout.connect(_on_victory_timer_timeout)
	add_child(_victory_timer)

	# Track name overlay
	_setup_track_label()

	for i in MAX_SFX_PLAYERS:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)

	_ensure_sfx_files()
	_build_playlist()
	print("[AudioManager] Found %d tracks in %s" % [_playlist.size(), MUSIC_DIR])

	# Start the playlist immediately (random first track)
	if _playlist.size() > 0:
		_playlist.shuffle()
		_playlist_index = 0
		_play_current()


func _build_playlist() -> void:
	## Scan audio/music/ for all .ogg files and build the playlist.
	## Excludes "Victory" since that's played on demand only.
	_playlist.clear()
	var dir := DirAccess.open(MUSIC_DIR)
	if dir == null:
		push_warning("AudioManager: Could not open music directory: %s" % MUSIC_DIR)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir():
			# Accept .ogg files (skip .import shadow files and .gdkeep)
			if file_name.ends_with(".ogg") and not file_name.ends_with(".import"):
				# Only skip the .gdkeep placeholder and Victory track
				if file_name != ".gdkeep" and not file_name.to_lower().begins_with("victory"):
					var full_path := MUSIC_DIR + file_name
					_playlist.append(full_path)
		file_name = dir.get_next()
	dir.list_dir_end()

	if _playlist.is_empty():
		push_warning("AudioManager: No .ogg files found in %s" % MUSIC_DIR)


func play_music(track_name: String) -> void:
	## Play a specific track by name. Interrupts the playlist; playlist resumes when it ends.
	var path := _resolve_track_path(track_name)
	if path.is_empty():
		return
	var stream := _load_audio(path)
	if stream:
		_playing_victory = (track_name.to_lower() == "victory")
		_playlist_active = false
		music_player.stream = stream
		music_player.play()


func play_victory_then_playlist() -> void:
	## Play the Victory track for 5 seconds, then resume the normal playlist loop.
	_playing_victory = true
	_playlist_active = false
	var path := _resolve_track_path("Victory")
	if path.is_empty():
		# No victory file found, just resume playlist
		_playlist_active = true
		_play_current()
		return
	var stream := _load_audio(path)
	if stream:
		music_player.stream = stream
		music_player.play()
		_show_track_name("Victory")
		# Start the 5-second cutoff timer
		_victory_timer.start(VICTORY_PLAY_DURATION)
	else:
		_playlist_active = true
		_play_current()


func _on_victory_timer_timeout() -> void:
	## Victory song has played for 5 seconds — cut it and move to next track.
	if _playing_victory:
		music_player.stop()
		_playing_victory = false
		_playlist_active = true
		_advance_and_play()


func stop_music() -> void:
	music_player.stop()
	_playlist_active = false
	_playing_victory = false


func start_playlist() -> void:
	## Restart the playlist from the beginning (reshuffled).
	_playlist.shuffle()
	_playlist_index = 0
	_playlist_active = true
	_playing_victory = false
	_play_current()


func _on_music_finished() -> void:
	if _playing_victory:
		# Victory ended naturally (before timer), stop timer and resume playlist
		_victory_timer.stop()
		_playing_victory = false
		_playlist_active = true
		_advance_and_play()
	elif _playlist_active:
		_advance_and_play()
	else:
		# A one-off track finished, resume playlist
		_playlist_active = true
		_advance_and_play()


func _advance_and_play() -> void:
	## Move to the next track. Reshuffle when we've gone through all tracks.
	if _playlist.is_empty():
		return
	_playlist_index += 1
	if _playlist_index >= _playlist.size():
		_playlist.shuffle()
		_playlist_index = 0
	_play_current()


func _play_current() -> void:
	## Play the track at the current playlist index.
	if _playlist.is_empty():
		return
	var path: String = _playlist[_playlist_index]
	var stream := _load_audio(path)
	if stream:
		music_player.stream = stream
		music_player.play()
		# Show track name on screen
		var file_name := path.get_file().get_basename()
		_show_track_name(file_name)
	else:
		# Skip unloadable tracks
		push_warning("AudioManager: Could not load track: %s" % path)
		_playlist.remove_at(_playlist_index)
		if _playlist.is_empty():
			return
		if _playlist_index >= _playlist.size():
			_playlist_index = 0
		_play_current()


func _load_audio(path: String) -> AudioStream:
	## Load an audio file. Works with both imported and raw .ogg/.wav files.
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	# Fallback: try loading directly even without .import file
	# (Godot can still load .ogg files if the OggVorbis importer is available)
	if FileAccess.file_exists(path):
		var stream := AudioStreamOggVorbis.load_from_file(path)
		if stream:
			return stream
	return null


func _resolve_track_path(track_name: String) -> String:
	## Find the full path for a track by name (checks .ogg then .wav).
	var path := MUSIC_DIR + track_name + ".ogg"
	if ResourceLoader.exists(path) or FileAccess.file_exists(path):
		return path
	path = MUSIC_DIR + track_name + ".wav"
	if ResourceLoader.exists(path) or FileAccess.file_exists(path):
		return path
	return ""


func _setup_track_label() -> void:
	## Create a CanvasLayer + Label for showing the current track name on screen.
	_track_label_layer = CanvasLayer.new()
	_track_label_layer.layer = 100  # On top of everything
	add_child(_track_label_layer)

	_track_label = Label.new()
	_track_label.text = ""
	_track_label.add_theme_font_size_override("font_size", 8)
	_track_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.9))
	_track_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_track_label.add_theme_constant_override("shadow_offset_x", 1)
	_track_label.add_theme_constant_override("shadow_offset_y", 1)
	# Position at bottom-center of the screen
	_track_label.anchors_preset = Control.PRESET_CENTER_BOTTOM
	_track_label.anchor_left = 0.5
	_track_label.anchor_right = 0.5
	_track_label.anchor_bottom = 1.0
	_track_label.anchor_top = 1.0
	_track_label.offset_top = -20.0
	_track_label.offset_bottom = -4.0
	_track_label.offset_left = -100.0
	_track_label.offset_right = 100.0
	_track_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_track_label.modulate.a = 0.0  # Start invisible
	_track_label_layer.add_child(_track_label)


func _show_track_name(track_name: String) -> void:
	## Briefly display the track name on screen, then fade out.
	if not _track_label:
		return
	_track_label.text = "♪ " + track_name
	track_changed.emit(track_name)

	# Kill any existing fade tween
	if _track_label_tween and _track_label_tween.is_valid():
		_track_label_tween.kill()

	# Fade in, hold, fade out
	_track_label.modulate.a = 1.0
	_track_label_tween = create_tween()
	_track_label_tween.tween_interval(3.0)  # Show for 3 seconds
	_track_label_tween.tween_property(_track_label, "modulate:a", 0.0, 1.0)


func play_sfx(sfx_name: String) -> void:
	var path := "res://audio/sfx/%s.wav" % sfx_name
	if not ResourceLoader.exists(path):
		# Try .ogg as fallback
		path = "res://audio/sfx/%s.ogg" % sfx_name
		if not ResourceLoader.exists(path):
			return
	var stream := load(path) as AudioStream
	if not stream:
		return
	for player in sfx_players:
		if not player.playing:
			player.stream = stream
			player.play()
			return
	# All players busy - use first one
	sfx_players[0].stream = stream
	sfx_players[0].play()


# ---------------------------------------------------------------------------
# SFX Placeholder Generation (editor only)
# ---------------------------------------------------------------------------

func _ensure_sfx_files() -> void:
	var required_sfx := [
		"hit", "attack", "coin", "levelup", "voiceCry", "voiceScream",
		"heal", "dogBark", "dogAttack", "dogUpgrade", "dogMonsterUpgrade",
		"machinegun"
	]
	for sfx_name in required_sfx:
		var wav_path := "res://audio/sfx/%s.wav" % sfx_name
		var ogg_path := "res://audio/sfx/%s.ogg" % sfx_name
		if not ResourceLoader.exists(wav_path) and not ResourceLoader.exists(ogg_path):
			_generate_placeholder_wav(sfx_name)


func _generate_placeholder_wav(sfx_name: String) -> void:
	# Generate a short beep/click WAV file as placeholder
	var sample_rate := 44100
	var duration := 0.1  # 100ms
	var num_samples := int(sample_rate * duration)

	# Create WAV data
	var data := PackedByteArray()
	var data_size := num_samples * 2  # 16-bit mono
	var file_size := 36 + data_size
	# RIFF header
	data.append_array("RIFF".to_ascii_buffer())
	data.append_array(_int32_to_bytes(file_size))
	data.append_array("WAVE".to_ascii_buffer())
	# fmt chunk
	data.append_array("fmt ".to_ascii_buffer())
	data.append_array(_int32_to_bytes(16))  # chunk size
	data.append_array(_int16_to_bytes(1))   # PCM format
	data.append_array(_int16_to_bytes(1))   # mono
	data.append_array(_int32_to_bytes(sample_rate))
	data.append_array(_int32_to_bytes(sample_rate * 2))  # byte rate
	data.append_array(_int16_to_bytes(2))   # block align
	data.append_array(_int16_to_bytes(16))  # bits per sample
	# data chunk
	data.append_array("data".to_ascii_buffer())
	data.append_array(_int32_to_bytes(data_size))
	# Generate a short click/beep unique per SFX
	for i in num_samples:
		var t := float(i) / float(sample_rate)
		var sample: int
		match sfx_name:
			"hit":
				sample = int(sin(t * 200.0 * TAU) * 8000.0 * maxf(0.0, 1.0 - t * 15.0))
			"attack":
				sample = int(sin(t * 400.0 * TAU) * 6000.0 * maxf(0.0, 1.0 - t * 12.0))
			"coin":
				sample = int(sin(t * 800.0 * TAU) * 5000.0 * maxf(0.0, 1.0 - t * 10.0))
			"levelup":
				sample = int(sin(t * (400.0 + t * 2000.0) * TAU) * 6000.0 * maxf(0.0, 1.0 - t * 8.0))
			"voiceCry":
				sample = int(sin(t * 150.0 * TAU) * 10000.0 * maxf(0.0, 1.0 - t * 5.0))
			"voiceScream":
				sample = int(sin(t * 600.0 * TAU) * 8000.0 * maxf(0.0, 1.0 - t * 6.0))
			"heal":
				sample = int(sin(t * (600.0 + t * 1000.0) * TAU) * 4000.0 * maxf(0.0, 1.0 - t * 8.0))
			"dogBark":
				sample = int(sin(t * 300.0 * TAU) * 7000.0 * maxf(0.0, 1.0 - t * 12.0))
			"dogAttack":
				sample = int(sin(t * 200.0 * TAU) * 9000.0 * maxf(0.0, 1.0 - t * 8.0))
			"machinegun":
				sample = int(sin(t * 100.0 * TAU) * 10000.0 * maxf(0.0, 1.0 - t * 20.0))
			_:
				sample = int(sin(t * 440.0 * TAU) * 5000.0 * maxf(0.0, 1.0 - t * 10.0))
		sample = clampi(sample, -32767, 32767)
		data.append_array(_int16_to_bytes(sample))

	var file := FileAccess.open("res://audio/sfx/%s.wav" % sfx_name, FileAccess.WRITE)
	if file:
		file.store_buffer(data)
		file.close()


func _int32_to_bytes(value: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(4)
	bytes[0] = value & 0xFF
	bytes[1] = (value >> 8) & 0xFF
	bytes[2] = (value >> 16) & 0xFF
	bytes[3] = (value >> 24) & 0xFF
	return bytes


func _int16_to_bytes(value: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	bytes.resize(2)
	bytes[0] = value & 0xFF
	bytes[1] = (value >> 8) & 0xFF
	return bytes
