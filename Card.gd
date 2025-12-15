extends Control

signal card_clicked(card_ref)

# --- 1. PERBAIKAN PATH VISUAL ---
# Label Nama, Deskripsi, Gambar ada di dalam "Content"
@onready var lbl_name = $Content/NameLabel
@onready var lbl_desc = $Content/DescLabel
@onready var card_art_rect = $Content/CardArt

# PERBAIKAN DI SINI:
# CostLabel ada di dalam "ManaDisplay"
@onready var lbl_cost = $ManaDisplay/CostLabel

@onready var click_button = $ClickButton 

# --- VARIABEL ---
var card_data = {}
var original_scale = Vector2(1, 1) 

# Cache posisi
var cached_pos = Vector2.ZERO   
var cached_rot = 0.0            
var cached_z_index = 0          

# Status Hover
var is_hovering = false

func _ready():
	original_scale = scale
	
	if click_button:
		click_button.pressed.connect(_on_button_pressed)
		click_button.mouse_entered.connect(_on_hover_enter)
		click_button.mouse_exited.connect(_on_hover_exit)
	
	if card_art_rect:
		card_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func setup_card(data):
	card_data = data
	
	# Update Teks
	if lbl_name: lbl_name.text = data["name"]
	if lbl_desc: lbl_desc.text = data["desc"]
	
	# Update Harga Mana (Pastikan dikonversi ke string)
	if lbl_cost: 
		lbl_cost.text = str(data["cost"])
	
	# Update Gambar
	if card_art_rect and data.has("art"):
		var texture_path = data["art"]
		if ResourceLoader.exists(texture_path):
			card_art_rect.texture = load(texture_path)
			card_art_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

# --- LOGIKA POSISI ---
func animate_to_position(target_pos, target_rot):
	cached_pos = target_pos
	cached_rot = target_rot
	cached_z_index = z_index 
	
	if not is_hovering:
		var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", target_pos, 0.4)
		tween.parallel().tween_property(self, "rotation_degrees", target_rot, 0.4)
		tween.parallel().tween_property(self, "scale", original_scale, 0.2)

# --- INTERAKSI MOUSE (TINGGI -60 & ANTI-JITTER) ---

func _on_button_pressed():
	card_clicked.emit(self)

func _on_hover_enter():
	is_hovering = true
	z_index = 100 
	
	var tween = create_tween().set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	
	# Tinggi pop-up (-60)
	var pop_up_height = -60
	var pop_up_pos = cached_pos + Vector2(0, pop_up_height) 
	
	tween.tween_property(self, "position", pop_up_pos, 0.2)
	tween.parallel().tween_property(self, "rotation_degrees", 0, 0.2)
	tween.parallel().tween_property(self, "scale", original_scale * 1.2, 0.2)

func _on_hover_exit():
	await get_tree().create_timer(0.05).timeout
	if click_button.get_global_rect().has_point(get_global_mouse_position()):
		return 
	
	is_hovering = false
	z_index = cached_z_index
	
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", cached_pos, 0.25)
	tween.parallel().tween_property(self, "rotation_degrees", cached_rot, 0.25)
	tween.parallel().tween_property(self, "scale", original_scale, 0.25)
