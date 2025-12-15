extends Node

# Database Kartu Final: HEAL diubah menjadi HYBRID, ditambah FINISHER

var card_db = [
	# --- TIER 1: KARTU MURAH ---
	{
		"id": 1,
		"name": "Bambu Runcing",
		"desc": "Serangan 4 Damage",
		"cost": 1,
		"type": "attack",
		"art": "res://cardart/snake.png",
		"question": "Siapa Proklamator RI?",
		"answers": ["Soekarno", "Hatta", "Sjahrir", "Tanjung"],
		"correct": 0
	},
	{
		"id": 2,
		"name": "Gerilya",
		"desc": "3 Dmg + 2 Block",
		"cost": 1,
		"type": "hybrid",
		"art": "res://cardart/rat.png",
		"question": "Kapan HUT RI?",
		"answers": ["17 Nov", "17 Agt", "20 Mei", "10 Nov"],
		"correct": 1
	},
	{
		"id": 3,
		"name": "Diplomasi",
		"desc": "Tambah 2 Mana",
		"cost": 0,
		"type": "utility",
		"art": "res://cardart/capy.png",
		"question": "Warna Bendera RI?",
		"answers": ["Kuning", "Merah Putih", "Hijau", "Hitam"],
		"correct": 1
	},
	{
		"id": 4,
		"name": "Benteng Stelsel",
		"desc": "Block 6 Damage",
		"cost": 1,
		"type": "defend",
		"art": "res://cardart/house.png",
		"question": "Istilah terkenal dari Pak Soekarno?",
		"answers": ["Jas Merah", "Pahlawan", "Presiden", "Bapak"],
		"correct": 0
	},

	# --- TIER 2: KARTU MENENGAH ---
	{
		"id": 5,
		"name": "Sumpah Palapa",
		"desc": "Serangan 8 Damage",
		"cost": 2,
		"type": "attack",
		"art": "res://cardart/baldeagle.png",
		"question": "Kerajaan Majapahit dipimpin?",
		"answers": ["Gajah Mada", "Pattimura", "Diponegoro", "Raden"],
		"correct": 0
	},
	{
		# KARTU HYBRID BARU (Heal -> Damage + Heal)
		"id": 6,
		"name": "P3K Perjuangan",
		"desc": "4 Damage + Pulihkan 6 HP", 
		"cost": 2,
		"type": "hybrid",
		"art": "res://cardart/duck.png",
		"question": "Apa nama lagu kebangsaan?",
		"answers": ["Indonesia Raya", "Kamulah", "Presiden", "Tanah"],
		"correct": 0
	},
	{
		"id": 7,
		"name": "Meriam Kuno",
		"desc": "Serangan 12 Damage",
		"cost": 3,
		"type": "attack",
		"art": "res://cardart/croc.png",
		"question": "Indonesia dijajah oleh?",
		"answers": ["Ghana", "Belanda", "Meksiko", "Denmark"],
		"correct": 1
	},

	# --- TIER 3: KARTU KUAT ---
	{
		# KARTU HYBRID BARU (Heal -> Damage + Heal)
		"id": 8,
		"name": "Reformasi",
		"desc": "5 Damage + Pulihkan 10 HP", 
		"cost": 3,
		"type": "hybrid",
		"art": "res://cardart/hamster.png",
		"question": "Presiden pertama RI?",
		"answers": ["Hatta", "Soeharto", "Soekarno", "Habibie"],
		"correct": 2
	},
	{
		"id": 9,
		"name": "Puputan",
		"desc": "Serangan 15 Damage",
		"cost": 4,
		"type": "attack",
		"art": "res://cardart/moose.png",
		"question": "Perjuangan di Bali disebut?",
		"answers": ["Puputan", "Perang", "Perlawanan", "Sikap"],
		"correct": 0
	},
	{
		"id": 10,
		"name": "Supersemar",
		"desc": "Tambah 3 Mana + 3 Block",
		"cost": 2,
		"type": "utility",
		"art": "res://cardart/pigeot.png",
		"question": "Siapa wakil Presiden RI pertama?",
		"answers": ["Bung Karno", "Bung Hatta", "Bung Syahrir", "Bung Tomo"],
		"correct": 1
	},
	
	# --- KARTU FINISHER BARU ---
	{
		"id": 11,
		"name": "Proklamasi Kemerdekaan",
		"desc": "Menghabiskan 100% sisa HP musuh.",
		"cost": 5, 
		"type": "finisher",
		"art": "res://cardart/flag.jpg",
		"question": "Proklamasi dikumandangkan pada pukul?",
		"answers": ["09.00", "10.00", "11.00", "12.00"],
		"correct": 1
	}
]

# Fungsi mengambil satu data kartu secara acak (RNG Murni)
func get_random_card_data():
	# Asumsi: randomize() dipanggil di GameManager._ready()
	var random_index = randi() % card_db.size()
	return card_db[random_index]

# Fungsi untuk mengambil kartu Finisher secara spesifik
func get_finisher_card_data():
	for card in card_db:
		if card.get("type") == "finisher":
			return card
			return null
