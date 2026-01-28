extends Control

# Narasi cerita
var story_lines = [
	"Namaku EMO...",
	"",
	"Aku hanya seorang anak biasa yang tinggal di pinggiran hutan.",
	"",
	"Setiap hari, aku harus melewati hutan lebat untuk pergi ke sekolah.",
	"",
	"Hutan ini penuh dengan tantangan dan misteri...",
	"",
	"Hari ini, perjalananku dimulai lagi.",
	"",
	"Aku harus bertahan... dan sampai ke sekolah dengan selamat!"
]

var current_line = 0
var current_char = 0
var typing_speed = 0.05
var is_typing = false
var can_continue = false

@onready var text_label = $RichTextLabel
@onready var continue_button = $Button
@onready var background = $TextureRect
@onready var text_background = $TextBackground  # Tambahkan ini untuk overlay gelap

func _ready():
	# Setup awal - semua mulai transparan
	text_label.text = ""
	text_label.modulate.a = 0
	continue_button.visible = false
	continue_button.modulate.a = 0
	background.modulate.a = 0
	text_background.modulate.a = 0  # TextBackground juga transparan
	
	continue_button.pressed.connect(_on_continue_pressed)
	
	# Fade in background gambar hutan dulu
	var tween_bg = create_tween()
	tween_bg.tween_property(background, "modulate:a", 1.0, 2.0)
	await tween_bg.finished
	
	# Fade in overlay gelap dan text area bersamaan
	var tween_overlay = create_tween()
	tween_overlay.set_parallel(true)
	tween_overlay.tween_property(text_background, "modulate:a", 1.0, 1.0)
	tween_overlay.tween_property(text_label, "modulate:a", 1.0, 1.0)
	await tween_overlay.finished
	
	# Mulai narasi
	await get_tree().create_timer(0.5).timeout
	show_next_line()

func _process(_delta):
	# Skip typing dengan Space atau Enter
	if Input.is_action_just_pressed("ui_accept") and is_typing:
		complete_current_line()
	elif Input.is_action_just_pressed("ui_accept") and can_continue:
		_on_continue_pressed()

func show_next_line():
	if current_line >= story_lines.size():
		# Cerita selesai, tampilkan tombol continue
		can_continue = true
		continue_button.visible = true
		
		# Fade in button
		var tween = create_tween()
		tween.tween_property(continue_button, "modulate:a", 1.0, 0.5)
		return
	
	is_typing = true
	can_continue = false
	current_char = 0
	
	# Typing effect
	var line = story_lines[current_line]
	text_label.text = ""
	
	for i in range(line.length()):
		text_label.text += line[i]
		current_char = i
		await get_tree().create_timer(typing_speed).timeout
	
	is_typing = false
	current_line += 1
	
	# Tunggu sebentar sebelum line berikutnya
	await get_tree().create_timer(0.8).timeout
	show_next_line()

func complete_current_line():
	# Skip typing, langsung tampilkan full text
	if current_line < story_lines.size():
		text_label.text = story_lines[current_line]
		is_typing = false

func _on_continue_pressed():
	# Fade out semua elemen
	var tween = create_tween()
	tween.set_parallel(true)  # Semua fade bersamaan
	tween.tween_property(text_label, "modulate:a", 0.0, 0.5)
	tween.tween_property(continue_button, "modulate:a", 0.0, 0.5)
	tween.tween_property(text_background, "modulate:a", 0.0, 0.5)
	tween.tween_property(background, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	
	# Transisi ke gameplay
	get_tree().change_scene_to_file("res://scenes/playground.tscn")
