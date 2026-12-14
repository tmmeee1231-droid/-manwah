extends Node3D

@export var fighter_scene: PackedScene
var player: CharacterBody3D
var enemy: CharacterBody3D
var camera_rig: Node3D
var status_label: Label
var player_hp: ProgressBar
var enemy_hp: ProgressBar
var selected_style := 0
var style_names := ["MANW WARRIOR", "VOLT STRIKER", "SHADOW FIGHTER", "CRIMSON DRAGON", "FROST BLADE", "SOLAR GUARDIAN", "VOID REAPER", "EMERALD PHANTOM"]
var style_colors := [Color(0.08, 0.35, 1.0), Color(0.05, 0.95, 0.75), Color(0.72, 0.18, 1.0), Color(0.95, 0.08, 0.12), Color(0.45, 0.82, 1.0), Color(1.0, 0.68, 0.12), Color(0.22, 0.12, 0.38), Color(0.08, 0.78, 0.32)]

func _ready() -> void:
	_build_arena()
	player = fighter_scene.instantiate()
	player.position = Vector3(-3, 0, 0)
	player.is_player = true
	player.fighter_name = style_names[selected_style]
	add_child(player)
	player.base_color = style_colors[selected_style]
	_set_fighter_color(player, style_colors[selected_style])
	enemy = fighter_scene.instantiate()
	enemy.position = Vector3(3, 0, -3)
	enemy.is_player = false
	enemy.fighter_name = "RIVAL"
	add_child(enemy)
	_set_fighter_color(enemy, Color(1.0, 0.12, 0.16))
	player.target = enemy
	enemy.target = player
	camera_rig = $CameraRig
	status_label = $HUD/Status
	player_hp = $HUD/PlayerHP
	enemy_hp = $HUD/EnemyHP
	status_label.text = "SOLO BATTLE  •  " + player.fighter_name + "  VS  RIVAL"
	_build_mobile_controls()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_T:
		_toggle_transformation()
	elif event.keycode >= KEY_1 and event.keycode <= KEY_3:
		_select_fighter(event.keycode - KEY_1)

func _process(delta: float) -> void:
	if is_instance_valid(player):
		var target_pos := player.global_position + Vector3(0, 3.0, 10.0)
		camera_rig.global_position = camera_rig.global_position.lerp(target_pos, delta * 3.0)
		camera_rig.look_at(player.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	if is_instance_valid(enemy) and is_instance_valid(player):
		player_hp.value = player.health
		enemy_hp.value = enemy.health

func _select_fighter(index: int) -> void:
	if not is_instance_valid(player) or index < 0 or index >= style_names.size():
		return
	selected_style = index
	player.fighter_name = style_names[index]
	player.base_color = style_colors[index]
	_set_fighter_color(player, style_colors[index])
	if player.transformed:
		player.transformed = false
		player.move_speed = 8.0
		player.boost_speed = 15.0
	status_label.text = "FIGHTER SELECTED: " + style_names[index]

func _toggle_transformation() -> void:
	if not is_instance_valid(player):
		return
	player.transform_fighter()
	status_label.text = player.fighter_name + ("  •  TRANSFORMED!" if player.transformed else "  •  NORMAL FORM")

func _set_fighter_color(fighter: Node3D, tint: Color) -> void:
	if fighter.has_method("set_fighter_tint"):
		fighter.set_fighter_tint(tint)
	var body_mesh := fighter.get_node_or_null("BodyMesh") as MeshInstance3D
	if body_mesh:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.metallic = 0.18
		material.roughness = 0.32
		material.emission_enabled = true
		material.emission = tint * 0.18
		body_mesh.material_override = material
	var aura := fighter.get_node_or_null("Aura") as OmniLight3D
	if aura:
		aura.light_color = tint

func _build_arena() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(70, 70)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.075, 0.085, 0.13)
	mat.roughness = 0.82
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(70, 0.5, 70)
	shape.shape = box
	shape.position.y = -0.3
	body.add_child(shape)
	add_child(body)
	for i in range(24):
		var pillar := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.35
		cylinder.bottom_radius = 0.65
		cylinder.height = randf_range(3.0, 9.0)
		pillar.mesh = cylinder
		pillar.position = Vector3(randf_range(-27, 27), cylinder.height / 2.0 - 0.1, randf_range(-27, 27))
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.11, 0.13, 0.2)
		pmat.emission_enabled = true
		pmat.emission = Color(0.06, 0.12, 0.35)
		pmat.emission_energy_multiplier = 0.35
		pillar.material_override = pmat
		add_child(pillar)

func _build_mobile_controls() -> void:
	var layer := $HUD
	var controls := [
		{"text":"◀", "action":"move_left", "x":24, "y":520},
		{"text":"▶", "action":"move_right", "x":144, "y":520},
		{"text":"▲", "action":"move_forward", "x":84, "y":460},
		{"text":"▼", "action":"move_back", "x":84, "y":580},
		{"text":"FLY +", "action":"fly_up", "x":250, "y":460},
		{"text":"FLY -", "action":"fly_down", "x":250, "y":540},
		{"text":"BOOST", "action":"boost", "x":1040, "y":590},
		{"text":"HIT", "action":"attack", "x":1110, "y":500},
		{"text":"KI", "action":"blast", "x":1190, "y":420},
		{"text":"TRANSFORM", "action":"transform", "x":1040, "y":330},
	]
	for item in controls:
		var button := Button.new()
		button.text = item.text
		button.position = Vector2(item.x, item.y)
		button.size = Vector2(112 if item.action.begins_with("fighter_") else 82, 54 if item.action.begins_with("fighter_") else 64)
		button.focus_mode = Control.FOCUS_NONE
		button.modulate = Color(1, 1, 1, 0.88)
		button.add_theme_font_size_override("font_size", 16)
		var action_name: String = item.action
		if action_name == "transform":
			button.pressed.connect(_toggle_transformation)
		elif action_name.begins_with("fighter_"):
			var fighter_index := int(action_name.get_slice("_", 1))
			button.pressed.connect(func(): _select_fighter(fighter_index))
		else:
			button.button_down.connect(func(): Input.action_press(action_name))
			button.button_up.connect(func(): Input.action_release(action_name))
		layer.add_child(button)
	for i in range(style_names.size()):
		var fighter_button := Button.new()
		fighter_button.text = str(i + 1) + "  " + style_names[i]
		fighter_button.position = Vector2(28 + (i % 2) * 122, 178 + int(i / 2) * 52)
		fighter_button.size = Vector2(114, 44)
		fighter_button.focus_mode = Control.FOCUS_NONE
		fighter_button.add_theme_font_size_override("font_size", 11)
		fighter_button.modulate = style_colors[i].lightened(0.35)
		var fighter_index := i
		fighter_button.pressed.connect(func(): _select_fighter(fighter_index))
		layer.add_child(fighter_button)
