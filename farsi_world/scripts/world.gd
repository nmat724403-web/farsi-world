extends Node3D

var player: CharacterBody3D
var status_label: Label
var lobby_layer: CanvasLayer
var selected_server := "شهر رنگین"
var server_label: Label

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_amusement_park()
	_spawn_player()
	_build_hud()

func _mat(color: Color, roughness := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	obj.position = pos
	obj.material_override = _mat(color)
	parent.add_child(obj)
	return obj

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.32, 0.58)
	sky_mat.sky_horizon_color = Color(0.62, 0.82, 0.96)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.8, 0.95)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)
	_box(self, Vector3(0, -0.6, 0), Vector3(150, 1, 150), Color(0.22, 0.52, 0.34))
	var ground_body := StaticBody3D.new()
	ground_body.position = Vector3(0, -0.6, 0)
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(150, 1, 150)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)
	add_child(ground_body)
	_box(self, Vector3(0, -0.02, 0), Vector3(18, 0.12, 120), Color(0.12, 0.14, 0.18))
	_box(self, Vector3(0, 0.05, 0), Vector3(0.22, 0.03, 120), Color(1.0, 0.82, 0.25))
	_box(self, Vector3(-10, 0.0, 0), Vector3(2, 0.22, 120), Color(0.62, 0.66, 0.7))
	_box(self, Vector3(10, 0.0, 0), Vector3(2, 0.22, 120), Color(0.62, 0.66, 0.7))

func _build_city() -> void:
	var colors := [Color(0.35,0.55,0.78), Color(0.78,0.82,0.88), Color(0.92,0.58,0.32), Color(0.42,0.68,0.62), Color(0.58,0.52,0.78)]
	for i in range(18):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -48.0 + float(i) * 5.6
		var h := 9.0 + float((i * 7) % 15)
		var x := side * (17.0 + float(i % 3) * 5.0)
		var building := _box(self, Vector3(x, h / 2.0, z), Vector3(9, h, 8), colors[i % colors.size()])
		building.material_override = _mat(colors[i % colors.size()])
		for floor in range(int(h / 2.5)):
			for win in range(3):
				_box(self, Vector3(x - 2.8 + win * 2.8, 1.8 + floor * 2.5, z + 4.06), Vector3(1.35, 1.1, 0.08), Color(0.55, 0.83, 0.98))
	for i in range(14):
		var z := -42.0 + i * 6.2
		for side in [-1.0, 1.0]:
			var x: float = side * 12.2
			_box(self, Vector3(x, 1.1, z), Vector3(0.45, 2.2, 0.45), Color(0.35, 0.22, 0.12))
			_box(self, Vector3(x, 3.0, z), Vector3(2.1, 2.0, 2.1), Color(0.12, 0.48, 0.24))

func _build_amusement_park() -> void:
	_box(self, Vector3(38, 0.05, 8), Vector3(48, 0.22, 48), Color(0.72, 0.75, 0.78))
	var center := Vector3(42, 12, 8)
	_box(self, center, Vector3(1.4, 1.4, 1.4), Color(1, 0.82, 0.22))
	for i in range(12):
		var a := TAU * float(i) / 12.0
		var p := center + Vector3(cos(a) * 9.0, sin(a) * 9.0, 0)
		_box(self, p, Vector3(2.0, 1.5, 1.5), [Color(0.95,0.25,0.3),Color(0.2,0.65,0.95),Color(0.98,0.72,0.18)][i % 3])
	_box(self, Vector3(42, 5.2, 8), Vector3(1.2, 10, 1.2), Color(0.35, 0.38, 0.45))
	for i in range(16):
		var x := 24.0 + i * 2.0
		var y: float = 5.0 + abs(sin(float(i) * 0.55)) * 5.0
		_box(self, Vector3(x, y, 24), Vector3(2.2, 0.45, 1.0), Color(0.92, 0.22, 0.3))
		_box(self, Vector3(x, y / 2.0, 24), Vector3(0.35, y, 0.35), Color(0.28, 0.3, 0.36))
	_box(self, Vector3(38, 5, -17), Vector3(22, 5, 1), Color(0.18, 0.32, 0.62))

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector3(0, 0.2, 18)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 2.7
	shape.shape = capsule
	shape.position.y = 1.35
	player.add_child(shape)
	add_child(player)
	player.set_physics_process(false)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(320, 100)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new()
	title.text = "دنیای فارسی | FARSI WORLD"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.08, 0.16, 0.28))
	box.add_child(title)
	status_label = Label.new()
	status_label.text = "به شهر خوش آمدی!  |  حرکت: WASD  |  پرش: Space"
	status_label.add_theme_color_override("font_color", Color(0.12, 0.18, 0.24))
	box.add_child(status_label)
	var hint := Label.new()
	hint.text = "برای چرخاندن دوربین، ماوس را حرکت بده."
	hint.add_theme_color_override("font_color", Color(0.2, 0.25, 0.3))
	box.add_child(hint)
	_build_lobby()

func _build_lobby() -> void:
	lobby_layer = CanvasLayer.new()
	lobby_layer.layer = 10
	add_child(lobby_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.055, 0.10, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby_layer.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 480)
	center.add_child(card)

	var content_box := VBoxContainer.new()
	content_box.add_theme_constant_override("separation", 14)
	card.add_child(content_box)

	var heading := Label.new()
	heading.text = "به دنیای فارسی خوش آمدی!"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color(0.08, 0.20, 0.36))
	content_box.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "یک سرور را انتخاب کن و وارد بازی شو"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	content_box.add_child(subtitle)

	server_label = Label.new()
	server_label.text = "سرور انتخاب‌شده: " + selected_server
	server_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	server_label.add_theme_font_size_override("font_size", 20)
	content_box.add_child(server_label)

	_add_server_button(content_box, "🌈  شهر رنگین  |  ۱۲ از ۲۰ بازیکن", "شهر رنگین")
	_add_server_button(content_box, "🎡  شهربازی  |  ۸ از ۲۰ بازیکن", "شهربازی")
	_add_server_button(content_box, "🏙️  میدان دوستی  |  ۵ از ۲۰ بازیکن", "میدان دوستی")

	var note := Label.new()
	note.text = "توجه: این فهرست در نسخه آزمایشی نمایشی است؛ اتصال آنلاین هنوز فعال نیست."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Color(0.42, 0.20, 0.08))
	content_box.add_child(note)

	var enter_button := Button.new()
	enter_button.text = "ورود به بازی"
	enter_button.custom_minimum_size = Vector2(0, 54)
	enter_button.add_theme_font_size_override("font_size", 22)
	enter_button.pressed.connect(_enter_selected_server)
	content_box.add_child(enter_button)

func _add_server_button(parent: VBoxContainer, button_text: String, server_name: String) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(func(): _select_server(server_name))
	parent.add_child(button)

func _select_server(server_name: String) -> void:
	selected_server = server_name
	server_label.text = "سرور انتخاب‌شده: " + selected_server

func _enter_selected_server() -> void:
	if lobby_layer:
		lobby_layer.queue_free()
		player.set_physics_process(true)
		status_label.text = "وارد " + selected_server + " شدی!  |  حرکت: WASD  |  پرش: Space"
