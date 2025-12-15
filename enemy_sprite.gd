extends AnimatedSprite2D

func _ready():
	play_idle()

func play_idle():
	if sprite_frames.has_animation("Idle"):
		sprite_frames.set_animation_loop("Idle", true)
		play("Idle")
	elif sprite_frames.has_animation("idle"):
		sprite_frames.set_animation_loop("idle", true)
		play("idle")

func play_attack():
	if sprite_frames.has_animation("Attack"):
		# --- PAKSA LOOP MATI ---
		sprite_frames.set_animation_loop("Attack", false)
		
		play("Attack")
		await animation_finished
		play_idle()
	else:
		print("ERROR: Animasi 'Attack' Musuh tidak ditemukan!")

func play_hurt():
	if sprite_frames.has_animation("Damaged"):
		# --- PAKSA LOOP MATI ---
		sprite_frames.set_animation_loop("Damaged", false)
		
		play("Damaged")
		await animation_finished
		play_idle()
	else:
		print("ERROR: Animasi 'Damaged' Musuh tidak ditemukan!")
