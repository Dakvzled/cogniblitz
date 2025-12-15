extends Node2D

# --- KONSTANTA & PENGATURAN GLOBAL IMPACT ---
const SLOW_MOTION_DURATION = 0.25 
const SLOW_MOTION_SCALE = 0.2    
const BASE_DECK_SIZE = 15 

# --- 1. REFERENSI UI & KAMERA ---
@onready var hand_area = $UI_Layer/HandArea
@onready var deck_pile_ui = $UI_Layer/DeckPile
@onready var deck_label = $UI_Layer/DeckPile/DeckLabel

@onready var mana_label = $UI_Layer/ManaDisplay/ManaLabel
@onready var mana_bar = $UI_Layer/ManaDisplay/ManaBar 

# REFERENSI HP BAR
@onready var player_hp_bar = $UI_Layer/PlayerHPBar
@onready var enemy_hp_bar = $UI_Layer/EnemyHPBar

@onready var btn_end_turn = $UI_Layer/BtnEndTurn

# Panel Kuis
@onready var quiz_panel = $UI_Layer/QuizPanel
@onready var question_text = $UI_Layer/QuizPanel/QuestionText
@onready var btn_answer_1 = $UI_Layer/QuizPanel/BtnAnswer1
@onready var btn_answer_2 = $UI_Layer/QuizPanel/BtnAnswer2
@onready var btn_answer_3 = $UI_Layer/QuizPanel/BtnAnswer3
@onready var btn_answer_4 = $UI_Layer/QuizPanel/BtnAnswer4

# REFERENSI NOTIFIKASI/FEEDBACK (DIGANTI NAMANYA)
@onready var feedback_notifier = $UI_Layer/FeedbackNotifier # <--- PATH HARUS DIGANTI
@onready var notifier_timer = $UI_Layer/FeedbackNotifier/NotifierTimer # <--- PATH HARUS DIGANTI

# REFERENSI SPRITE ANIMASI
@onready var player_sprite = $PlayerSprite
@onready var enemy_sprite = $EnemySprite

# REFERENSI AUDIO
@onready var bgm_player = $BGMPlayer 
@onready var sfx_player_attack = $PlayerAttackSFX
@onready var sfx_player_hurt = $PlayerHurtSFX
@onready var sfx_enemy_hurt = $EnemyHurtSFX 

# REFERENSI CAMERA (PENTING UNTUK IMPACT EFFECT)
@onready var camera_2d = $Camera2D 

# --- REFERENSI VICTORY/GAME OVER ---
@onready var victory_panel = $UI_Layer/VictoryPanel 
@onready var btn_restart = $UI_Layer/VictoryPanel/RestartButton
@onready var btn_quit = $UI_Layer/VictoryPanel/QuitButton
@onready var victory_label = $UI_Layer/VictoryPanel/VictoryLabel
@onready var screen_dimmer = $UI_Layer/VictoryPanel/ScreenDimmer 

# --- PATH SCENE (PENTING!) ---
const GAME_SCENE_PATH = "res://GameScene.tscn" 
const MAIN_MENU_SCENE_PATH = "res://MainMenu.tscn" 

# --- 2. SETTING VISUAL ---
const HAND_WIDTH_SPREAD = 60.0  
const ARCH_HEIGHT = 20.0        
const FAN_ROTATION = 5.0        

# --- 3. DATA GAME ---
var db_script = preload("res://QuizDatabase.gd").new() 
var card_scene = preload("res://Card.tscn")

const MAX_HAND_SIZE = 6
const MAX_MANA_CAP = 5 
const STARTING_HAND_COUNT = 4 

# STATS PERTARUNGAN
var player_max_hp = 40
var player_current_hp = 40
var player_block = 0 

var enemy_max_hp = 50
var enemy_current_hp = 50

var current_turn_mana_cap = 1
var current_mana = 1
var deck_data = []           
var start_deck_count = 0     
var active_card_ref = null   
var game_active = true       

# --- 4. FUNGSI UTAMA ---
func _ready():
	# Inisialisasi UI
	if quiz_panel: quiz_panel.visible = false
	
	# --- PERBAIKAN: SEMBUNYIKAN NOTIFIER SAAT START ---
	if feedback_notifier: feedback_notifier.visible = false 
	
	# PASTIKAN SEMUA LAPISAN VICTORY DISEMBUNYIKAN DI AWAL
	if victory_panel: victory_panel.visible = false 
	if screen_dimmer: screen_dimmer.visible = false
	
	# Setup UI
	if mana_bar:
		mana_bar.max_value = MAX_MANA_CAP
		mana_bar.show_percentage = false
		
	_setup_hp_bars()
	
	# Hubungkan Tombol & Timer
	if btn_end_turn:
		btn_end_turn.pressed.connect(_on_end_turn_pressed)
		
	btn_answer_1.pressed.connect(func(): _check_answer(0))
	btn_answer_2.pressed.connect(func(): _check_answer(1))
	btn_answer_3.pressed.connect(func(): _check_answer(2))
	btn_answer_4.pressed.connect(func(): _check_answer(3))
	
	# Hubungkan Notifikasi Mana
	if notifier_timer:
		notifier_timer.timeout.connect(_hide_notifier) # <--- NAMA FUNGSI DIGANTI
		
	# KONEKSI TOMBOL VICTORY (Solusi Stabil call_deferred)
	if btn_restart:
		btn_restart.pressed.connect(_on_restart_pressed)
	if btn_quit:
		btn_quit.pressed.connect(_on_quit_pressed) 
	
	_initialize_deck()
	_start_game()

func _setup_hp_bars():
	if player_hp_bar:
		player_hp_bar.max_value = player_max_hp
		player_hp_bar.value = player_current_hp
		
	if enemy_hp_bar:
		enemy_hp_bar.max_value = enemy_max_hp
		enemy_hp_bar.value = enemy_current_hp

func _initialize_deck():
	randomize()
	# Ambil kartu acak untuk 15 slot pertama
	for i in range(BASE_DECK_SIZE):
		deck_data.append(db_script.get_random_card_data())
	
	# --- IMPLEMENTASI: MEMASTIKAN KARTU FINISHER SELALU DI AKHIR ---
	var finisher_card = db_script.get_finisher_card_data()
	if finisher_card:
		deck_data.append(finisher_card) 
		print("Kartu Finisher ditambahkan ke akhir Dek.")
	
	start_deck_count = deck_data.size()
	_update_deck_ui()

func _start_game():
	game_active = true
	print("--- GAME START ---")
	current_turn_mana_cap = 1
	
	if bgm_player:
		bgm_player.play()
	
	_start_player_turn()
	
	for i in range(STARTING_HAND_COUNT - 1): 
		_draw_card()

# --- FASE PLAYER ---
func _start_player_turn():
	if not game_active: return 
	
	current_mana = current_turn_mana_cap
	player_block = 0 
	
	_update_ui_mana()
	_update_deck_ui()
	print("Block Reset. Mana Refilled.")
	
	if btn_end_turn:
		btn_end_turn.disabled = false

	
	_draw_card() 

func _draw_card():
	if deck_data.is_empty():
		_update_deck_ui()
		return
	
	var data = deck_data.pop_front()
	
	if hand_area.get_child_count() < MAX_HAND_SIZE:
		_spawn_card_visual(data)
	else:
		print("Hand Penuh! Kartu terbakar.")
	
	_update_deck_ui()

# --- VISUAL KARTU ---
func _spawn_card_visual(data_dict):
	var new_card = card_scene.instantiate()
	hand_area.add_child(new_card)
	
	if new_card.has_method("setup_card"):
		new_card.setup_card(data_dict)
	
	new_card.card_clicked.connect(_on_card_selected_to_play)
	
	await get_tree().process_frame 
	_update_hand_layout()

func _update_hand_layout():
	var cards = hand_area.get_children()
	var card_count = cards.size()
	if card_count == 0: return

	var center_index = (card_count - 1) / 2.0
	var center_pos_x = hand_area.size.x / 2.0
	var center_pos_y = hand_area.size.y / 2.0
	
	for i in range(card_count):
		var card = cards[i]
		var distance = i - center_index
		
		var final_x = center_pos_x + (distance * HAND_WIDTH_SPREAD) - (card.size.x / 2)
		var final_y = center_pos_y + (abs(distance) * ARCH_HEIGHT)
		var final_rot = distance * FAN_ROTATION
		
		if card.has_method("animate_to_position"):
			card.animate_to_position(Vector2(final_x, final_y), final_rot)
		else:
			card.position = Vector2(final_x, final_y)
			card.rotation_degrees = final_rot
		card.z_index = i

# --- UI UPDATE ---
func _update_deck_ui():
	if deck_label:
		deck_label.text = str(deck_data.size()) + " / " + str(start_deck_count)
	if deck_pile_ui:
		deck_pile_ui.modulate.a = 0.5 if deck_data.is_empty() else 1.0

func _update_ui_mana():
	if mana_label:
		mana_label.text = str(current_mana) + "/" + str(current_turn_mana_cap)
	if mana_bar:
		var tween = create_tween()
		tween.tween_property(mana_bar, "value", current_mana, 0.2)

# --- FUNGSI NOTIFIER UNIVERSAL ---
func _show_notifier(message: String):
	if feedback_notifier and notifier_timer:
		feedback_notifier.text = message
		feedback_notifier.modulate.a = 1.0 
		feedback_notifier.visible = true
		
		var tween = create_tween()
		tween.tween_property(feedback_notifier, "scale", Vector2(1.2, 1.2), 0.1).set_ease(Tween.EASE_OUT)
		tween.tween_property(feedback_notifier, "scale", Vector2(1.0, 1.0), 0.1).set_ease(Tween.EASE_OUT)
		
		notifier_timer.start()

func _hide_notifier():
	if feedback_notifier:
		var tween = create_tween()
		tween.tween_property(feedback_notifier, "modulate:a", 0.0, 0.3)
		await tween.finished
		feedback_notifier.visible = false

# --- INTERAKSI KARTU & KUIS ---
func _on_card_selected_to_play(card_ref):
	if not game_active: return 
	
	var cost = card_ref.card_data["cost"]
	if current_mana < cost:
		_show_notifier("MANA KURANG!") # <--- PANGGILAN BARU
		return 
	
	active_card_ref = card_ref
	var data = active_card_ref.card_data
	
	if quiz_panel:
		quiz_panel.visible = true
		question_text.text = data["question"]
		btn_answer_1.text = data["answers"][0]
		btn_answer_2.text = data["answers"][1]
		btn_answer_3.text = data["answers"][2]
		btn_answer_4.text = data["answers"][3]
		
	# --- PERBAIKAN: SEMBUNYIKAN END TURN BUTTON SAAT KUIS AKTIF ---
	if btn_end_turn:
		btn_end_turn.visible = false

func _check_answer(index_jawaban):
	if active_card_ref == null: return
	if not game_active: return
	
	var data = active_card_ref.card_data
	
	if index_jawaban == data["correct"]:
		print("Jawaban Benar!")
		_execute_card_effect(active_card_ref)
	else:
		print("Jawaban Salah! Kartu hangus.")
	
	_discard_active_card()

# --- LOGIKA EFEK KARTU (COMBAT) ---
func _execute_card_effect(card_ref):
	current_mana -= card_ref.card_data["cost"]
	_update_ui_mana()
	
	var type = card_ref.card_data.get("type", "attack")
	var desc = card_ref.card_data["desc"]
	var value = _extract_number_from_string(desc)
	
	print("Tipe: ", type, " | Nilai: ", value)
	
	# --- LOGIKA KARTU FINISHER BARU ---
	if type == "finisher":
		var remaining_hp = enemy_current_hp
		_damage_enemy(remaining_hp) 
		_show_notifier("KEMENANGAN MUTLAK!") # <--- PANGGILAN BARU
		
	elif type == "attack":
		_damage_enemy(value)
		_show_notifier(str(value) + " DAMAGE DIBERIKAN") # <--- PANGGILAN BARU
	
	elif type == "defend":
		player_block += value
		_show_notifier(str(value) + " BLOCK DIDAPAT") # <--- PANGGILAN BARU
		
	elif type == "heal":
		_heal_player(value)
		_show_notifier(str(value) + " HP DIPULIHKAN") # <--- PANGGILAN BARU
		
	elif type == "utility":
		current_mana += value
		if current_mana > MAX_MANA_CAP: current_mana = MAX_MANA_CAP
		_update_ui_mana()
		_show_notifier("+" + str(value) + " MANA DIBERIKAN") # <--- PANGGILAN BARU
		
	elif type == "hybrid":
		# Logika hybrid untuk kartu-kartu Anda
		if card_ref.card_data.id == 2: # Gerilya: 3 Dmg + 2 Block
			_damage_enemy(3)
			player_block += 2
			_show_notifier("3 DMG & 2 BLOCK DIDAPAT") # <--- PANGGILAN BARU
		elif card_ref.card_data.id == 6: # P3K Perjuangan: 4 Damage + 6 Heal
			_damage_enemy(4) 
			_heal_player(6)
			_show_notifier("4 DMG & 6 HP DIPULIHKAN") # <--- PANGGILAN BARU
		elif card_ref.card_data.id == 8: # Reformasi: 5 Damage + 10 Heal
			_damage_enemy(5) 
			_heal_player(10)
			_show_notifier("5 DMG & 10 HP DIPULIHKAN") # <--- PANGGILAN BARU
		elif card_ref.card_data.id == 10: # Supersemar: Utility Hybrid
			current_mana += 3 
			if current_mana > MAX_MANA_CAP: current_mana = MAX_MANA_CAP
			player_block += 3
			_show_notifier("+3 MANA & 3 BLOCK DIDAPAT") # <--- PANGGILAN BARU

func _damage_enemy(amount):
	if not game_active: return
	
	if player_sprite and player_sprite.has_method("play_attack"):
		player_sprite.play_attack()
	
	if sfx_player_attack:
		sfx_player_attack.play()
	
	# --- IMPLEMENTASI IMPACT EFFECT (PLAYER MENYERANG MUSUH) ---
	await _apply_impact_effect(enemy_sprite.position) 
	
	enemy_current_hp -= amount
	if enemy_current_hp < 0: enemy_current_hp = 0
	
	# Update Bar
	if enemy_hp_bar:
		var tween = create_tween()
		tween.tween_property(enemy_hp_bar, "value", enemy_current_hp, 0.3)
		await tween.finished
	
	if enemy_sprite and enemy_sprite.has_method("play_hurt"):
		enemy_sprite.play_hurt()
	
	if sfx_enemy_hurt:
		sfx_enemy_hurt.play()
		
	print("Enemy HP saat ini: ", enemy_current_hp)
	
	if enemy_current_hp <= 0:
		print("!!! PANGGILAN VICTORY: Enemy HP habis saat ini")
		_handle_victory() 
		return
	
func _heal_player(amount):
	player_current_hp += amount
	if player_current_hp > player_max_hp: player_current_hp = player_max_hp
	
	if player_hp_bar:
		var tween = create_tween()
		tween.tween_property(player_hp_bar, "value", player_current_hp, 0.3)
	print("Player Healed. HP: ", player_current_hp)

func _extract_number_from_string(text: String) -> int:
	var regex = RegEx.new()
	regex.compile("\\d+") 
	var result = regex.search(text)
	if result:
		return int(result.get_string())
	return 0

func _discard_active_card():
	quiz_panel.visible = false
	if active_card_ref != null:
		active_card_ref.queue_free()
		active_card_ref = null
		
	# --- PERBAIKAN: TAMPILKAN KEMBALI END TURN BUTTON ---
	if btn_end_turn:
		btn_end_turn.visible = true
		
	await get_tree().process_frame 
	_update_hand_layout()

# --- FASE END TURN & MUSUH ---
func _on_end_turn_pressed():
	if not game_active: return 
	
	if btn_end_turn:
		btn_end_turn.disabled = true

	
	end_player_turn()

func end_player_turn():
	_start_enemy_turn()

func _start_enemy_turn():
	if not game_active: return 
	
	print(">> Enemy Phase...")
	
	await get_tree().create_timer(1.0).timeout
	
	var enemy_damage = randi_range(3, 7)
	print("Musuh menyerang: ", enemy_damage)
	
	if enemy_sprite and enemy_sprite.has_method("play_attack"):
		enemy_sprite.play_attack()
		
	# --- IMPLEMENTASI IMPACT EFFECT (MUSUH MENYERANG PLAYER) ---
	await _apply_impact_effect(player_sprite.position)
	
	var damage_masuk = enemy_damage - player_block
	if damage_masuk < 0: damage_masuk = 0
	
	player_current_hp -= damage_masuk
	if player_current_hp < 0: player_current_hp = 0
	
	# Update UI Player HP
	if player_hp_bar:
		var tween = create_tween()
		tween.tween_property(player_hp_bar, "value", player_current_hp, 0.3)
		await tween.finished 
	
	if player_sprite and player_sprite.has_method("play_hurt"):
		player_sprite.play_hurt()

	if sfx_player_hurt:
		sfx_player_hurt.play()
		
	print("Player kena damage: ", damage_masuk, " (Block: ", player_block, ")")
	print("Player HP saat ini: ", player_current_hp)
	
	if player_current_hp <= 0:
		print("!!! PANGGILAN GAME OVER: Player HP habis saat ini")
		_handle_game_over() 
		return 
	
	await get_tree().create_timer(1.0).timeout
	_prepare_next_turn()

func _prepare_next_turn():
	if current_turn_mana_cap < MAX_MANA_CAP:
		current_turn_mana_cap += 1
	_start_player_turn()

# --- FUNGSI BARU: EFEK IMPACT KAMERA ---
func _apply_impact_effect(target_position: Vector2):
	if camera_2d:
		# 1. SLOW MOTION AKTIF
		Engine.time_scale = SLOW_MOTION_SCALE
		
		# 2. FOKUS KAMERA (MENGGUNAKAN SMOOTHING)
		camera_2d.position = target_position 
		
		# 3. TUNGGU DURASI SLOW MOTION
		await get_tree().create_timer(SLOW_MOTION_DURATION, false).timeout
		
		# 4. KEMBALIKAN WAKTU DAN KAMERA
		Engine.time_scale = 1.0
		camera_2d.position = Vector2.ZERO 
	else:
		await get_tree().create_timer(0.4).timeout


# --- LOGIKA VICTORY / GAME OVER ---

func _handle_victory():
	game_active = false
	print("--- PLAYER MENANG! ---")
	
	if bgm_player: bgm_player.stop() 
	
	if victory_panel:
		if victory_label:
			victory_label.text = "VICTORY"
		
		if screen_dimmer: screen_dimmer.visible = true
		victory_panel.visible = true
		
		get_tree().paused = true 

func _handle_game_over():
	game_active = false
	print("--- GAME OVER! ---")
	
	if bgm_player: bgm_player.stop() 
	
	if victory_panel:
		if victory_label:
			victory_label.text = "GAME OVER"
			
		if screen_dimmer: screen_dimmer.visible = true
		victory_panel.visible = true
		
		get_tree().paused = true

# --- FUNGSI NAVIGASI TOMBOL (SOLUSI STABIL) ---

func _on_restart_pressed():
	call_deferred("_execute_restart") 

func _on_quit_pressed():
	call_deferred("_execute_quit")
	
func _execute_restart():
	if is_inside_tree():
		get_tree().paused = false
		var error = get_tree().change_scene_to_file(GAME_SCENE_PATH)
		if error != OK:
			print("ERROR: Gagal memuat scene game untuk restart. Path salah?")

func _execute_quit():
	if is_inside_tree():
		get_tree().paused = false 
		var error = get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
		if error != OK:
			print("ERROR: Gagal memuat Main Menu. Pastikan path benar dan scene ada.")
