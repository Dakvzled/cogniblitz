extends Control

# --- REFERENSI UI ---
# Sesuai screenshot Anda: MainMenu -> MenuContainer -> Tombol
@onready var btn_play = $MenuContainer/BtnPlay
@onready var btn_quit = $MenuContainer/BtnQuit
@onready var btn_materi = $MenuContainer/BtnMateri # Jika tombol ini mau dipakai

func _ready():
	# Menghubungkan sinyal klik tombol
	btn_play.pressed.connect(_on_btn_play_pressed)
	btn_quit.pressed.connect(_on_btn_quit_pressed)
	
	# Jika tombol materi mau difungsikan juga:
	if btn_materi:
		btn_materi.pressed.connect(_on_btn_materi_pressed)

# Fungsi saat tombol Play ditekan
func _on_btn_play_pressed():
	print("Pindah ke Gamescene...")
	# PENTING: Pastikan nama file scene game Anda sama persis (Besar/Kecil berpengaruh)
	# Di screenshot Anda tertulis "Gamescene.tscn"
	get_tree().change_scene_to_file("res://Gamescene.tscn")

# Fungsi saat tombol Quit ditekan
func _on_btn_quit_pressed():
	print("Keluar Game")
	get_tree().quit()

# Fungsi saat tombol Materi ditekan (Opsional)
func _on_btn_materi_pressed():
	print("Masuk ke Materi (Belum dibuat scenenya)")
	# Nanti bisa diganti dengan:
	# get_tree().change_scene_to_file("res://MateriScene.tscn")
