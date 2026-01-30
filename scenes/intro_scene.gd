extends Control

# Narasi cerita
var story_lines = [
	"Namaku EMO...",
	"Aku hanya seorang anak biasa yang tinggal di pinggiran hutan.",
	"Setiap hari, aku harus melewati hutan lebat untuk pergi ke sekolah.",
	"Hutan ini penuh dengan tantangan dan misteri...",
	"Hari ini, perjalananku dimulai lagi.",
	"Aku harus bertahan... dan sampai ke sekolah dengan selamat!"
]

var current_line = 0
var typing_speed = 0.04 # Sedikit lebih cepat agar tidak bosan
var is_typing = false
var can_continue = false

@onready var text_label = $RichTextLabel
@onready var continue_button = $Button
@onready var background = $TextureRect
@onready var text_background = $TextBackground

func _ready():
	# Setup awal
	text_label.bbcode_enabled = true # Pastikan BBCode aktif
	text_label.text = ""
	text_label.modulate.a = 0
	continue_button.visible = false
	continue_button.modulate.a = 0
	background.modulate.a = 0
	text_background.modulate.a = 0
	
	continue_button.pressed.connect(_on_continue_pressed)
	
	# Animasi masuk
	var tween = create_tween()
	tween.tween_property(background, "modulate:a", 1.0, 2.0)
	tween.parallel().tween_property(text_background, "modulate:a", 0.7, 1.0) # 0.7 agar agak transparan
	tween.parallel().tween_property(text_label, "modulate:a", 1.0, 1.0)
	await tween.finished
	
	show_next_line()

func _process(_delta):
	if Input.is_action_just_pressed("ui_accept"):
		if is_typing:
			complete_current_line()
		elif can_continue:
			_on_continue_pressed()
		# Opsi: tambahkan input untuk mempercepat ke line berikutnya jika tidak sedang mengetik

func show_next_line():
	if current_line >= story_lines.size():
		finish_intro()
		return
	
	is_typing = true
	var line_to_add = story_lines[current_line]
	
	# JANGAN hapus text_label.text agar tulisan sebelumnya tetap ada
	# Tambahkan baris baru jika ini bukan baris pertama
	if current_line > 0:
		text_label.text += "\n\n" 
	
	# Efek mengetik per karakter
	for i in range(line_to_add.length()):
		if not is_typing: break # Berhenti jika di-skip
		text_label.text += line_to_add[i]
		# Scroll otomatis ke bawah agar teks terbaru selalu kelihatan
		var v_scroll = text_label.get_v_scroll_bar()
		v_scroll.value = v_scroll.max_value
		await get_tree().create_timer(typing_speed).timeout
	
	is_typing = false
	current_line += 1
	
	# Tunggu input pemain atau otomatis lanjut (di sini saya buat otomatis dengan delay)
	await get_tree().create_timer(1.2).timeout
	show_next_line()

func complete_current_line():
	# Langsung tamatkan baris yang sedang diketik
	is_typing = false
	# Kita perlu sedikit trik di sini karena teks sudah ditambah sebagian
	# Cara termudah: Refresh seluruh teks sampai baris saat ini
	var full_text = ""
	for i in range(current_line + 1):
		full_text += story_lines[i] + "\n\n"
	text_label.text = full_text

func finish_intro():
	can_continue = true
	continue_button.visible = true
	create_tween().tween_property(continue_button, "modulate:a", 1.0, 0.5)

func _on_continue_pressed():
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 1.0) # Fade out seluruh scene
	await tween.finished
	get_tree().change_scene_to_file("res://scenes/playground.tscn")
