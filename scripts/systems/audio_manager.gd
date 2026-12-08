class_name AudioManager
extends Node
## Áudio da Etapa 5: efeitos sonoros e música de fundo gerados por código
## (AudioStreamWAV sintetizado), sem nenhum arquivo de áudio baixado.
## Sons: ataque, dano recebido, moeda, morte de monstro e subida de nível.
## Música: um loop por região (vila e floresta), com volume e mudo.
## Não depende de nós de cena: pode ser instanciado e testado sem abrir o jogo.

const MIX_RATE := 22050
const SFX_IDS := ["ataque", "dano", "moeda", "morte_monstro", "subiu_nivel"]
const MUSIC_REGIONS := ["vila", "floresta"]

var volume := 0.8
var muted := false

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _music_player: AudioStreamPlayer = null
var _current_region := ""
var _streams := {}


func _ready() -> void:
	_build_streams()
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	add_child(_music_player)
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer%d" % i
		add_child(p)
		_sfx_players.append(p)
	_apply_volume()


## Gera todos os sons uma vez (efeitos + loops de música).
func _build_streams() -> void:
	_streams["ataque"] = _tone(220.0, 110.0, 0.12, "quadrada", 0.5)
	_streams["dano"] = _tone(160.0, 60.0, 0.2, "quadrada", 0.6)
	_streams["moeda"] = _melody([880.0, 1318.5], 0.09, "seno", 0.5)
	_streams["morte_monstro"] = _tone(300.0, 50.0, 0.3, "ruido", 0.6)
	_streams["subiu_nivel"] = _melody([523.25, 659.25, 783.99, 1046.5], 0.12, "seno", 0.55)
	_streams["musica_vila"] = _music_loop(
		[523.25, 659.25, 783.99, 1046.5, 783.99, 659.25, 587.33, 523.25,
		659.25, 783.99, 659.25, 523.25, 587.33, 659.25, 523.25, 0.0], 0.5)
	_streams["musica_floresta"] = _music_loop(
		[440.0, 523.25, 659.25, 523.25, 440.0, 349.23, 392.0, 440.0,
		523.25, 659.25, 523.25, 440.0, 392.0, 349.23, 392.0, 0.0], 0.5)


## Toca um efeito. Devolve false se o id não existe.
func play_sfx(sfx_id: String) -> bool:
	if not _streams.has(sfx_id):
		return false
	if _sfx_players.is_empty():
		return false
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = _streams[sfx_id]
	player.play()
	return true


## Começa a música da região ("vila" ou "floresta"). "" para a música.
func set_music(region: String) -> bool:
	if region == "":
		stop_music()
		return true
	if not MUSIC_REGIONS.has(region):
		return false
	if region == _current_region and _music_player.playing:
		return true
	_current_region = region
	_music_player.stream = _streams["musica_" + region]
	_music_player.play()
	return true


func stop_music() -> void:
	_current_region = ""
	_music_player.stop()


func current_music() -> String:
	return _current_region


## Volume de 0.0 a 1.0 (aplica a efeitos e música).
func set_volume(value: float) -> void:
	volume = clampf(value, 0.0, 1.0)
	_apply_volume()


func set_muted(value: bool) -> void:
	muted = value
	_apply_volume()


func _apply_volume() -> void:
	var db := -80.0 if muted or volume <= 0.0 else linear_to_db(volume)
	if _music_player != null:
		_music_player.volume_db = db
	for p in _sfx_players:
		p.volume_db = db


## Gera um tom com varredura de frequência (freq0 -> freq1) e envelope.
func _tone(freq0: float, freq1: float, duration: float, wave: String, vol: float) -> AudioStreamWAV:
	var count := int(MIX_RATE * duration)
	var data := PackedByteArray()
	data.resize(count)
	var phase := 0.0
	for i in count:
		var t := float(i) / MIX_RATE
		var frac := float(i) / maxi(count - 1, 1)
		var freq := lerpf(freq0, freq1, frac)
		phase += TAU * freq / MIX_RATE
		var env := 1.0 - frac
		env *= env
		var sample := _wave_value(wave, phase) * vol * env
		data[i] = int(clampf(128.0 + sample * 127.0, 0.0, 255.0))
	return _make_stream(data)


## Gera uma sequência de notas (0.0 = pausa) com o mesmo timbre.
func _melody(notes: Array, note_duration: float, wave: String, vol: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	for freq in notes:
		var count := int(MIX_RATE * note_duration)
		var phase := 0.0
		for i in count:
			var frac := float(i) / maxi(count - 1, 1)
			var env := 1.0
			if frac < 0.1:
				env = frac / 0.1
			elif frac > 0.7:
				env = 1.0 - (frac - 0.7) / 0.3
			phase += TAU * float(freq) / MIX_RATE
			var sample := _wave_value(wave, phase) * vol * env
			data.append(int(clampf(128.0 + sample * 127.0, 0.0, 255.0)))
	return _make_stream(data)


## Loop de música: melodia suave com uma nota grave de base a cada 2 s.
func _music_loop(notes: Array, note_duration: float) -> AudioStreamWAV:
	var stream := _melody(notes, note_duration, "seno", 0.35)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = stream.data.size()
	return stream


func _wave_value(wave: String, phase: float) -> float:
	match wave:
		"quadrada":
			return 1.0 if sin(phase) >= 0.0 else -1.0
		"ruido":
			return randf() * 2.0 - 1.0
		_:
			return sin(phase)


func _make_stream(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream


func to_dict() -> Dictionary:
	return {"volume": volume, "muted": muted}


static func from_dict(data: Dictionary) -> AudioManager:
	var am := AudioManager.new()
	am.volume = clampf(float(data.get("volume", 0.8)), 0.0, 1.0)
	am.muted = bool(data.get("muted", false))
	return am
