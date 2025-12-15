extends CanvasLayer # Sesuaikan jika Anda menggunakan CanvasLayer

# --- PATH SCENE (HARUS SAMA DENGAN GAMEMANAGER) ---
const GAME_SCENE_PATH = "res://GameScene.tscn" 
const MAIN_MENU_SCENE_PATH = "res://MainMenu.tscn"

# Di sini, GameManager yang memicu fungsi _handle_victory/_handle_game_over
# akan membuat get_tree().paused = true

# --- LOGIKA RESTART ---
func _on_restart_button_pressed():
	# 1. Pastikan game tidak lagi di-pause
	get_tree().paused = false 
	
	# 2. Ganti scene ke scene game yang sedang dimainkan
	var error = get_tree().change_scene_to_file(GAME_SCENE_PATH)
	if error != OK:
		print("ERROR: Gagal memuat scene game untuk restart.")

# --- LOGIKA QUIT ---
func _on_quit_button_pressed():
	# 1. Pastikan game tidak lagi di-pause
	get_tree().paused = false 
	
	# 2. Ganti scene ke Main Menu
	var error = get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
	if error != OK:
		print("ERROR: Gagal memuat Main Menu. Path salah?")
	# Jika Anda tidak punya Main Menu, gunakan get_tree().quit() untuk menutup aplikasi
