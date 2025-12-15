extends AnimatedSprite2D

func _ready():
	play_idle()

func play_idle():
	# Idle HARUS Loop (True)
	if sprite_frames.has_animation("Idle"):
		sprite_frames.set_animation_loop("Idle", true) 
		play("Idle")
	elif sprite_frames.has_animation("idle"):
		sprite_frames.set_animation_loop("idle", true)
		play("idle")

func play_attack():
	if sprite_frames.has_animation("Attack"):
		# --- PAKSA LOOP MATI (FORCE OFF) ---
		# Ini akan menimpa settingan editor
		sprite_frames.set_animation_loop("Attack", false)
		
		play("Attack")
		await animation_finished
		play_idle()
	else:
		print("ERROR: Animasi 'Attack' tidak ditemukan!")

func play_hurt():
	if sprite_frames.has_animation("Damaged"):
		# --- PAKSA LOOP MATI (FORCE OFF) ---
		sprite_frames.set_animation_loop("Damaged", false)
		
		play("Damaged")
		await animation_finished
		play_idle()
	else:
		print("ERROR: Animasi 'Damaged' tidak ditemukan!")
