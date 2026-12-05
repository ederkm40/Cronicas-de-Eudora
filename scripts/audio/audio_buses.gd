class_name AudioBuses
extends RefCounted
## Barramentos de áudio do jogo (0.11-alpha), criados por código: nada de arquivo de layout.
##
##   Master ─┬─ Musica     (MusicDirector; com reverberação de salão)
##           ├─ Efeitos    (SoundBank: ataques, magias, impactos, inimigos, chefes, coletas...)
##           │    └─ Ambiente (som contínuo da região)
##           └─ Interface  (cliques e confirmações dos menus)
##
## Os volumes vêm das configurações (0 a 100%). A curva é perceptiva: a amplitude é o
## quadrado da fração, então 50% soa como "metade" (cerca de -12 dB) e não quase igual a 100%.
## "Som" desligado cala o Master inteiro, música incluída.

const MUSIC := &"Musica"
const SFX := &"Efeitos"
const UI := &"Interface"
const AMBIENCE := &"Ambiente"
const SILENT_DB := -80.0
## Destino de cada barramento (todos acabam no Master).
const SENDS := {MUSIC: &"Master", SFX: &"Master", AMBIENCE: SFX, UI: &"Master"}
const SETTINGS_KEYS := {
	MUSIC: "volume_musica",
	SFX: "volume_efeitos",
	UI: "volume_interface",
}


## Cria os barramentos que faltam (pode chamar quantas vezes quiser).
static func ensure() -> void:
	for bus: StringName in SENDS:
		if AudioServer.get_bus_index(bus) != -1:
			continue
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus)
		if bus == MUSIC:
			var reverb := AudioEffectReverb.new()
			reverb.room_size = 0.55
			reverb.damping = 0.6
			reverb.wet = 0.18
			reverb.dry = 1.0
			AudioServer.add_bus_effect(index, reverb)
	# Os destinos depois de todos existirem (Ambiente manda para Efeitos).
	for bus: StringName in SENDS:
		AudioServer.set_bus_send(AudioServer.get_bus_index(bus), SENDS[bus])


## Volume em dB para uma porcentagem (0 = silêncio).
static func percent_to_db(percent: int) -> float:
	if percent <= 0:
		return SILENT_DB
	var fraction := clampf(percent / 100.0, 0.0, 1.0)
	return linear_to_db(fraction * fraction)


## Aplica as configurações: volumes de cada barramento e o "Som" geral.
static func apply(settings: GameSettings) -> void:
	ensure()
	for bus: StringName in SETTINGS_KEYS:
		var index := AudioServer.get_bus_index(bus)
		var percent := settings.volume(SETTINGS_KEYS[bus])
		AudioServer.set_bus_volume_db(index, percent_to_db(percent))
		AudioServer.set_bus_mute(index, percent <= 0)
	AudioServer.set_bus_mute(0, not bool(settings.values.som))


## Volume atual de um barramento em dB (testes e a sala de música).
static func volume_db(bus: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))


static func is_muted(bus: StringName) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus))
