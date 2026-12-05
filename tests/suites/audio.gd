extends "res://tests/suites/base.gd"
## Sistema de áudio da 0.11-alpha: barramentos e volumes (GameSettings v3), SoundBank v2,
## síntese da música (MusicSynth), música adaptativa (MusicDirector + MusicCues) e a sala de
## música do menu. A música toca de verdade: o driver de áudio "Dummy" do modo headless também
## mistura, e o AudioEffectCapture mede o som que sai do barramento Musica.

const MENU_SCENE := "res://scenes/menu.tscn"
const TESTS := [
	"test_barramentos_e_curva_de_volume",
	"test_configuracoes_v3_e_migracao",
	"test_controles_de_volume",
	"test_volumes_aplicados_na_partida",
	"test_soundbank_categorias_e_filas",
	"test_partituras_validas",
	"test_sintese_gera_audio_em_laco",
	"test_estados_e_camadas",
	"test_transicao_cruzada_e_retomada",
	"test_prioridade_e_trava",
	"test_musica_sai_no_barramento",
	"test_gatilhos_da_partida",
	"test_sala_de_musica",
]


func _director() -> MusicDirector:
	var director := MusicDirector.ensure(runner)
	await process_frame
	director.render_all_now()
	director.reset()
	return director


## Espera tempo de verdade (o áudio é misturado no relógio real, não no quadro fixo).
func _wait_real(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame


func test_barramentos_e_curva_de_volume() -> void:
	AudioBuses.ensure()
	AudioBuses.ensure()  # de novo: não duplica
	for bus: StringName in [AudioBuses.MUSIC, AudioBuses.SFX, AudioBuses.UI, AudioBuses.AMBIENCE]:
		var index := AudioServer.get_bus_index(bus)
		_check(index != -1, "barramento %s existe" % bus)
		var same := 0
		for i in AudioServer.bus_count:
			same += int(AudioServer.get_bus_name(i) == bus)
		_check(same == 1, "%s não se repete" % bus)
	_check(
		AudioServer.get_bus_send(AudioServer.get_bus_index(AudioBuses.AMBIENCE)) == AudioBuses.SFX,
		"o ambiente passa pelos efeitos"
	)
	_check(
		AudioServer.get_bus_send(AudioServer.get_bus_index(AudioBuses.MUSIC)) == &"Master",
		"a música vai ao Master"
	)
	_check(_near(AudioBuses.percent_to_db(100), 0.0), "100% = 0 dB")
	_check(_near(AudioBuses.percent_to_db(50), -12.04, 0.05), "50% soa como metade (-12 dB)")
	_check(AudioBuses.percent_to_db(0) <= -80.0, "0% = silêncio")
	_check(AudioBuses.percent_to_db(30) < AudioBuses.percent_to_db(60), "mais volume, mais alto")


func test_configuracoes_v3_e_migracao() -> void:
	var path := TEST_SETTINGS
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"versao": 2, "mao": "canhoto", "som": false, "tremor": false}')
	file.close()
	var settings := GameSettings.load_from(path)
	_check(settings.loaded_version == 2, "leu a versão 2")
	_check(settings.values.mao == "canhoto" and not settings.values.som, "o resto foi mantido")
	_check(settings.volume("volume_musica") == 60, "música no padrão (60%)")
	_check(settings.volume("volume_efeitos") == 100, "efeitos no padrão (100%)")
	_check(settings.volume("volume_interface") == 80, "interface no padrão (80%)")
	settings.adjust_volume("volume_musica", -2)
	_check(settings.volume("volume_musica") == 40, "−2 passos = 40%")
	settings.adjust_volume("volume_musica", 20)
	_check(settings.volume("volume_musica") == 100, "não passa de 100%")
	settings.adjust_volume("volume_musica", -20)
	_check(settings.volume("volume_musica") == 0, "não passa de 0%")
	settings.save()
	var again := GameSettings.load_from(path)
	_check(again.loaded_version == 3, "salvo na versão 3")
	_check(again.volume("volume_musica") == 0 and again.values.mao == "canhoto", "restaurado")
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(
		'{"versao": 3, "volume_musica": 150, "volume_efeitos": "x", "volume_interface": 70.0}'
	)
	file.close()
	var bad := GameSettings.load_from(path)
	_check(bad.volume("volume_musica") == 60, "volume fora de 0-100 volta ao padrão")
	_check(bad.volume("volume_efeitos") == 100, "volume que não é número volta ao padrão")
	_check(bad.volume("volume_interface") == 70, "número do JSON (70.0) vira 70")
	_check(bad.load_issues.size() == 2, "os dois problemas registrados")
	DirAccess.remove_absolute(path)


func test_controles_de_volume() -> void:
	await _close_game()
	_delete_save()
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	runner.root.add_child(menu)
	current_scene = menu
	game = menu
	await process_frame
	menu.show_screen(&"configuracoes")
	await _frames(2)
	var panel := menu.settings_panel()
	for key: String in GameSettings.VOLUME_KEYS:
		var less := panel.step_button(key, -1)
		var more := panel.step_button(key, 1)
		_check(less != null and more != null, "%s tem − e +" % key)
		_check(less.custom_minimum_size.y >= 64.0 and less.custom_minimum_size.x >= 64.0, "tocável")
		_check(panel.option_button(key).text.ends_with("%"), "valor em porcentagem")
	var music := panel.option_button("volume_musica")
	panel.step_button("volume_musica", -1).pressed.emit()
	await process_frame
	_check(music.text == "50%", "− baixa 10%")
	_check(GameSettings.load_from(TEST_SETTINGS).volume("volume_musica") == 50, "gravado na hora")
	_check(_near(AudioBuses.volume_db(AudioBuses.MUSIC), AudioBuses.percent_to_db(50)), "aplicado")
	for i in 6:
		panel.step_button("volume_musica", -1).pressed.emit()
	await process_frame
	_check(music.text == "0%", "chega a 0%")
	_check(panel.step_button("volume_musica", -1).disabled, "em 0%, − desativado")
	_check(AudioBuses.is_muted(AudioBuses.MUSIC), "0% cala a música")
	_check(
		GameSettings.load_from(TEST_SETTINGS).values.mao == "destro", "não mexe nas outras opções"
	)
	panel.option_button("som").pressed.emit()
	await process_frame
	_check(AudioServer.is_bus_mute(0), "Som desligado cala tudo (Master)")
	panel.option_button("som").pressed.emit()
	await process_frame
	_check(not AudioServer.is_bus_mute(0), "Som ligado de novo")


func test_volumes_aplicados_na_partida() -> void:
	var settings := GameSettings.load_from(TEST_SETTINGS)
	settings.values.volume_efeitos = 30
	settings.values.volume_interface = 0
	settings.values.volume_musica = 60
	settings.save()
	await _new_game(false, true)  # mantém o arquivo de configurações
	_check(_near(AudioBuses.volume_db(AudioBuses.SFX), AudioBuses.percent_to_db(30)), "efeitos")
	_check(AudioBuses.is_muted(AudioBuses.UI), "interface em 0% calada")
	_check(_near(AudioBuses.volume_db(AudioBuses.MUSIC), AudioBuses.percent_to_db(60)), "música")
	game.pause_menu.option_button("som").pressed.emit()
	await process_frame
	_check(AudioServer.is_bus_mute(0) and not game.sounds.enabled, "Som desligado na pausa")
	game.pause_menu.option_button("som").pressed.emit()
	await process_frame
	DirAccess.remove_absolute(TEST_SETTINGS)


func test_soundbank_categorias_e_filas() -> void:
	await _new_game()
	var sounds: SoundBank = game.sounds
	var fixed := sounds.player_count()
	var ambience_count := 1 if sounds._ambience_player != null else 0
	_check(
		fixed == SoundBank.VOICES + SoundBank.UI_VOICES + ambience_count,
		"players fixos desde o começo"
	)
	for sound: StringName in SoundBank.CATEGORY_OF:
		_check(sounds.has_sound(sound), "o som %s existe" % sound)
		_check(SoundBank.CATEGORIES.has(SoundBank.CATEGORY_OF[sound]), "%s tem categoria" % sound)
	for sound: StringName in [&"bau", &"derrota", &"magia", &"ui_clique", &"ui_voltar"]:
		_check(sounds.has_sound(sound), "som novo %s" % sound)
	_check(sounds.category_of(&"ui_clique") == &"interface", "clique é interface")
	_check(sounds.category_of(&"sapo") == &"regiao", "som de região")
	for i in 40:
		sounds._clock += 1.0
		sounds.play(&"explosao")
		sounds.play(&"ui_clique")
	_check(sounds.player_count() == fixed, "tocar muito não cria players")
	var buses := {}
	for child in sounds.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			buses[(child as AudioStreamPlayer).bus] = true
	_check(buses.has(AudioBuses.SFX) and buses.has(AudioBuses.UI), "efeitos e interface separados")
	sounds.play_ambience(&"necropole")
	_check(
		sounds.player_count() == SoundBank.VOICES + SoundBank.UI_VOICES + 1,
		"um player de ambiente, só"
	)
	var ambience: AudioStreamPlayer = sounds._ambience_player
	_check(ambience.bus == AudioBuses.AMBIENCE, "ambiente no barramento próprio")
	var stream := sounds.stream_of(&"sino")
	sounds.register(&"teste_novo", stream, &"magia", -20.0, 0.5)
	_check(
		sounds.has_sound(&"teste_novo") and sounds.category_of(&"teste_novo") == &"magia",
		"registro"
	)
	_check(sounds.play(&"teste_novo") and not sounds.play(&"teste_novo"), "intervalo do registro")
	sounds.stop_all()
	_check(sounds.playing_count() == 0 and not ambience.playing, "stop_all para tudo")


func test_partituras_validas() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MusicDirector.DATA))
	var pieces: Dictionary = data.pecas
	for id: String in pieces:
		var piece: Dictionary = pieces[id]
		var bars := String(piece.acordes).split(" ", false).size()
		var beats := int(piece.tempos)
		for track: Dictionary in piece.faixas:
			if track.has("notas"):
				var total := 0.0
				for token: String in String(track.notas).split(" ", false):
					total += float(token.get_slice(":", 1))
				_check(_near(total, bars * beats), "%s: a melodia fecha os compassos" % id)
			for key in ["ritmo", "ritmo_fim"]:
				if track.has(key):
					_check(String(track[key]).length() == 16, "%s: ritmo de 16 passos" % id)
		for chord: String in String(piece.acordes).split(" ", false):
			_check(MusicSynth.chord_tones(chord, 3).size() == 3, "acorde %s" % chord)
	var needed := [
		"exploracao", "combate", "combate_intenso", "chefe", "evento", "vitoria", "derrota"
	]
	for state: String in needed:
		_check(data.estados.has(state), "estado %s" % state)
	for state: String in data.estados:
		var info: Dictionary = data.estados[state]
		_check(pieces.has(info.peca), "%s usa uma peça que existe" % state)
	_check(MusicSynth.note_number("A4") == 69 and MusicSynth.note_number("C#5") == 73, "notas")
	_check(MusicSynth.chord_tones("Dm", 3) == [50, 53, 57], "Ré menor: Ré, Fá, Lá")


func test_sintese_gera_audio_em_laco() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MusicDirector.DATA))
	var synth := MusicSynth.new("trilha", data.pecas.trilha)
	var steps := 0
	while not synth.step(3000):
		steps += 1
	_check(steps > 3, "gerada em vários passos curtos (%d)" % steps)
	_check(synth.stream.stream_count == synth.layers.size(), "uma faixa por camada")
	_check(synth.layers == ["base", "melodia", "combate", "intenso"], "camadas da trilha")
	for i in synth.layers.size():
		var wav: AudioStreamWAV = synth.stream.get_sync_stream(i)
		_check(wav.loop_mode == AudioStreamWAV.LOOP_FORWARD, "camada em laço")
		_check(wav.loop_end == synth.length, "todas do mesmo tamanho")
		var peak := 0
		var data_bytes := wav.data
		for j in range(0, data_bytes.size(), 64):
			peak = maxi(peak, absi(data_bytes.decode_s16(j)))
		_check(peak > 1500, "camada %s não é silêncio" % synth.layers[i])
		_check(peak < 32767, "camada %s sem estourar" % synth.layers[i])
		# Laço sem corte: o fim e o começo são vizinhos (o final das notas voltou ao começo).
		var last := data_bytes.decode_s16(data_bytes.size() - 2)
		var first := data_bytes.decode_s16(0)
		_check(absi(last - first) < 6000, "o laço fecha sem salto (%s)" % synth.layers[i])
	var stinger := MusicSynth.new("vitoria", data.pecas.vitoria)
	while not stinger.step(100000):
		pass
	var once: AudioStreamWAV = stinger.stream.get_sync_stream(0)
	_check(once.loop_mode == AudioStreamWAV.LOOP_DISABLED, "a vitória toca uma vez")


func test_estados_e_camadas() -> void:
	var director := await _director()
	_check(director.request(&"exploracao"), "pede exploração")
	_check(director.piece == &"trilha" and director.transitions == 1, "toca a trilha")
	_check(director.layers_on() == ["base", "melodia"], "camadas da exploração")
	_check(
		director.request(&"exploracao") and director.transitions == 1, "pedir de novo não reinicia"
	)
	_check(director.playing_decks() == 1, "um deck tocando")
	director.request(&"combate")
	_check(director.transitions == 1, "combate: mesma peça, sem reiniciar")
	_check(director.layers_on().has("combate"), "a camada de combate entra")
	director.request(&"combate_intenso")
	_check(director.layers_on().size() == 4, "intenso: todas as camadas")
	await _wait_real(1.8)
	_check(director.layer_volume_db("intenso") > -1.0, "a camada intensa chegou ao volume cheio")
	director.request(&"exploracao")
	await _wait_real(1.8)
	_check(director.layer_volume_db("combate") <= -50.0, "a camada de combate saiu")
	_check(not director.request(&"nao_existe"), "estado desconhecido é ignorado")
	director.reset()


func test_transicao_cruzada_e_retomada() -> void:
	var director := await _director()
	director.crossfade = 0.5
	director.request(&"exploracao")
	await _wait_real(1.2)
	director.request(&"chefe")
	_check(director.playing_decks() == 2, "durante a transição, os dois decks tocam")
	var saved := director.saved_position(&"trilha")
	_check(saved > 0.5, "a trilha guardou onde parou (%.2f s)" % saved)
	await _wait_real(1.0)
	_check(director.playing_decks() == 1, "depois da transição, só o chefe")
	director.request(&"chefe_furia")
	_check(director.transitions == 2 and director.layers_on().has("furia"), "fúria: só camadas")
	director.request(&"exploracao")
	var position := director.active_deck().get_playback_position()
	_check(position >= saved - 0.05, "a trilha volta de onde parou (%.2f s)" % position)
	_check(director.deck(0).get_parent() == director and director.get_child_count() == 2, "2 decks")
	director.crossfade = 2.0
	director.reset()


func test_prioridade_e_trava() -> void:
	var director := await _director()
	director.request(&"combate")
	director.request(&"vitoria")
	_check(director.locked and director.piece == &"vitoria", "a vitória toca e trava")
	_check(not director.request(&"combate"), "combate não interrompe a vitória")
	_check(not director.request(&"chefe"), "nem o chefe")
	_check(director.request(&"derrota"), "mesma prioridade (100) pode trocar")
	director.release()
	_check(director.request(&"exploracao"), "solta a trava, a música volta")
	director.stop_music(0.1)
	await _wait_real(0.4)
	_check(director.playing_decks() == 0 and director.state == &"", "parar silencia")
	director.reset()


func test_musica_sai_no_barramento() -> void:
	var director := await _director()
	var bus := AudioServer.get_bus_index(AudioBuses.MUSIC)
	var capture := AudioEffectCapture.new()
	AudioServer.add_bus_effect(bus, capture)
	AudioServer.set_bus_volume_db(bus, 0.0)
	AudioServer.set_bus_mute(bus, false)
	director.crossfade = 0.2
	director.request(&"combate")
	await _wait_real(1.0)
	capture.clear_buffer()
	await _wait_real(0.6)
	var loud := _rms(capture)
	_check(loud > 0.005, "a música soa no barramento Musica (RMS %.4f)" % loud)
	director.stop_music(0.1)
	await _wait_real(0.5)
	capture.clear_buffer()
	await _wait_real(0.4)
	var quiet := _rms(capture)
	_check(quiet < loud * 0.1, "parada, fica em silêncio (RMS %.4f)" % quiet)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	director.crossfade = 2.0
	director.reset()


static func _rms(capture: AudioEffectCapture) -> float:
	var frames := capture.get_frames_available()
	if frames <= 0:
		return 0.0
	var buffer := capture.get_buffer(frames)
	var acc := 0.0
	for v: Vector2 in buffer:
		acc += v.x * v.x
	return sqrt(acc / frames)


func test_gatilhos_da_partida() -> void:
	await _director()
	await _new_game()
	var cues: MusicCues = game.music
	_check(cues != null and cues.director != null, "a partida tem os gatilhos da música")
	_check(cues.desired_state() == &"exploracao", "sem inimigos: exploração")
	for i in 30:
		game.enemies.spawn_at(game.player.global_position + Vector3(8.0 + i * 0.1, 0.0, 6.0))
	_check(cues.desired_state() == &"combate", "30 inimigos: combate")
	for i in 100:
		game.enemies.spawn_at(game.player.global_position + Vector3(-9.0, 0.0, 7.0 + i * 0.05))
	_check(cues.desired_state() == &"combate_intenso", "130 inimigos: combate intenso")
	cues.update()
	_check(cues.director.state == &"combate_intenso", "o diretor recebe o estado")
	game.start_encounter()
	_check(cues.desired_state() == &"chefe", "chefe em cena")
	game.boss.phase = 2
	_check(cues.desired_state() == &"chefe_furia", "2ª fase: fúria")
	game.boss.phase = 1
	paused = true
	cues.update()
	_check(cues.director.ducked, "pausa abaixa a música")
	paused = false
	cues.update()
	_check(not cues.director.ducked, "volta ao normal")
	game.player.invulnerable = false
	game.player.take_damage(1.0e9, "teste")
	await _frames(3)
	cues.update()
	_check(cues.director.state == &"derrota" and cues.director.locked, "derrota toca e trava")
	_check(game.sounds.played.get(&"derrota", 0) == 1, "e o som de derrota")
	cues.director.reset()


func test_sala_de_musica() -> void:
	await _close_game()
	var director := await _director()
	var menu: MainMenu = (load(MENU_SCENE) as PackedScene).instantiate()
	runner.root.add_child(menu)
	current_scene = menu
	game = menu
	await process_frame
	var nav := menu.nav_button(&"musica")
	_check(nav != null and nav.is_visible_in_tree(), "Sala de música na tela inicial")
	nav.pressed.emit()
	await _frames(2)
	var room := menu.music_room()
	_check(menu.current_screen() == &"musica", "abre a sala")
	_check(room.status_text().contains("Nada tocando"), "começa em silêncio")
	for state: StringName in MusicRoomPanel.STATES:
		_check(room.button_for("estado", String(state)) != null, "botão do estado %s" % state)
	room.button_for("estado", "chefe").pressed.emit()
	await process_frame
	_check(director.state == &"chefe", "tocar no estado toca a música")
	_check(room.status_text().contains("Chefe"), "a tela diz o que toca")
	room.button_for("efeito", "bau").pressed.emit()
	_check(room.sounds.played.get(&"bau", 0) == 1, "efeito de exemplo toca")
	_check(room.sounds.played.get(&"ui_clique", 0) >= 1, "o toque tem som de interface")
	menu.back_button().pressed.emit()
	await _frames(2)
	_check(director.state == &"", "sair da sala para a música")
	director.reset()
