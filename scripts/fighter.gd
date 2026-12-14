extends CharacterBody3D

@export var fighter_name := "WARRIOR"
@export var is_player := false
@export var move_speed := 8.0
@export var boost_speed := 15.0
@export var health := 100.0
var target: Node3D
var energy := 100.0
var attack_cooldown := 0.0
var blast_cooldown := 0.0
var ai_timer := 0.0
var transformed := false
var base_color := Color(0.08, 0.35, 1.0)
var visual_rig: Node3D
var body_material: StandardMaterial3D
var anim_time := 0.0
var left_arm_visual: Node3D
var right_arm_visual: Node3D
var left_leg_visual: Node3D
var right_leg_visual: Node3D
var eye_material: StandardMaterial3D

func _ready() -> void:
	_build_humanoid()

func _build_humanoid() -> void:
	var old_body := get_node_or_null("BodyMesh")
	if old_body:
		old_body.visible = false
	visual_rig = Node3D.new()
	visual_rig.name = "VisualRig"
	add_child(visual_rig)
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = base_color
	body_material.metallic = 0.12
	body_material.roughness = 0.34
	body_material.emission_enabled = true
	body_material.emission = base_color * 0.12
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.88, 0.62, 0.43)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.045, 0.055, 0.09)
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(1.0, 0.68, 0.12)
	accent.metallic = 0.55
	accent.roughness = 0.22
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.92, 0.95, 1.0)
	trim.metallic = 0.35
	trim.roughness = 0.25
	eye_material = StandardMaterial3D.new()
	eye_material.albedo_color = Color(0.08, 0.9, 1.0)
	eye_material.emission_enabled = true
	eye_material.emission = Color(0.05, 0.65, 1.0)
	eye_material.emission_energy_multiplier = 2.5
	_add_sphere("Torso", Vector3(0, 1.12, 0), Vector3(0.48, 0.62, 0.30), body_material)
	_add_sphere("ChestArmor", Vector3(0, 1.43, -0.015), Vector3(0.49, 0.30, 0.31), body_material)
	_add_sphere("Head", Vector3(0, 1.95, 0), Vector3(0.28, 0.32, 0.27), skin)
	_add_sphere("LeftEye", Vector3(-0.115, 1.99, -0.238), Vector3(0.065, 0.035, 0.025), eye_material)
	_add_sphere("RightEye", Vector3(0.115, 1.99, -0.238), Vector3(0.065, 0.035, 0.025), eye_material)
	_add_sphere("LeftBrow", Vector3(-0.115, 2.055, -0.235), Vector3(0.085, 0.025, 0.035), dark)
	_add_sphere("RightBrow", Vector3(0.115, 2.055, -0.235), Vector3(0.085, 0.025, 0.035), dark)
	_add_sphere("JawGuard", Vector3(0, 1.79, -0.08), Vector3(0.19, 0.09, 0.18), skin)
	_add_sphere("Hair", Vector3(0, 2.22, 0.02), Vector3(0.34, 0.23, 0.30), dark)
	for i in range(7):
		var spike := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.015
		cone.bottom_radius = 0.13
		cone.height = 0.38
		spike.mesh = cone
		spike.position = Vector3((i - 3) * 0.105, 2.42 + (0.10 if i % 2 == 0 else 0.0), -0.01)
		spike.rotation_degrees.z = float(i - 2) * -13.0
		spike.material_override = dark
		visual_rig.add_child(spike)
	_add_limb("LeftArm", Vector3(-0.57, 1.30, 0), Vector3(-0.72, 0.92, -0.02), 0.14, body_material)
	_add_limb("RightArm", Vector3(0.57, 1.30, 0), Vector3(0.72, 0.92, -0.02), 0.14, body_material)
	left_arm_visual = visual_rig.get_node_or_null("LeftArm")
	right_arm_visual = visual_rig.get_node_or_null("RightArm")
	_add_sphere("LeftShoulderArmor", Vector3(-0.57, 1.43, 0), Vector3(0.25, 0.20, 0.27), accent)
	_add_sphere("RightShoulderArmor", Vector3(0.57, 1.43, 0), Vector3(0.25, 0.20, 0.27), accent)
	_add_sphere("ChestEmblem", Vector3(0, 1.42, -0.30), Vector3(0.12, 0.13, 0.035), trim)
	_add_sphere("WaistBelt", Vector3(0, 0.88, 0), Vector3(0.43, 0.12, 0.31), accent)
	_add_sphere("BeltCore", Vector3(0, 0.89, -0.30), Vector3(0.10, 0.08, 0.035), trim)
	_add_sphere("NeckGuard", Vector3(0, 1.69, 0), Vector3(0.19, 0.12, 0.20), dark)
	_add_sphere("LeftGlove", Vector3(-0.72, 0.88, -0.02), Vector3(0.16, 0.15, 0.16), accent)
	_add_sphere("RightGlove", Vector3(0.72, 0.88, -0.02), Vector3(0.16, 0.15, 0.16), accent)
	_add_limb("LeftLeg", Vector3(-0.22, 0.72, 0), Vector3(-0.24, 0.25, 0), 0.17, dark)
	_add_limb("RightLeg", Vector3(0.22, 0.72, 0), Vector3(0.24, 0.25, 0), 0.17, dark)
	left_leg_visual = visual_rig.get_node_or_null("LeftLeg")
	right_leg_visual = visual_rig.get_node_or_null("RightLeg")
	_add_sphere("LeftKneeGuard", Vector3(-0.24, 0.42, -0.13), Vector3(0.16, 0.13, 0.09), accent)
	_add_sphere("RightKneeGuard", Vector3(0.24, 0.42, -0.13), Vector3(0.16, 0.13, 0.09), accent)
	_add_sphere("LeftBoot", Vector3(-0.24, 0.12, -0.08), Vector3(0.19, 0.13, 0.29), accent)
	_add_sphere("RightBoot", Vector3(0.24, 0.12, -0.08), Vector3(0.19, 0.13, 0.29), accent)

func _add_sphere(part_name: String, pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh_instance.mesh = sphere
	mesh_instance.position = pos
	mesh_instance.scale = size * 2.0
	mesh_instance.material_override = material
	visual_rig.add_child(mesh_instance)

func _add_limb(part_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius * 0.82
	cylinder.bottom_radius = radius
	cylinder.height = start.distance_to(finish)
	mesh_instance.mesh = cylinder
	mesh_instance.position = (start + finish) * 0.5
	mesh_instance.look_at(mesh_instance.position + (finish - start).normalized(), Vector3.FORWARD)
	mesh_instance.material_override = material
	visual_rig.add_child(mesh_instance)

func set_fighter_tint(tint: Color) -> void:
	base_color = tint
	if body_material:
		body_material.albedo_color = tint
		body_material.emission = tint * (0.12 if not transformed else 0.55)
	var aura := get_node_or_null("Aura") as OmniLight3D
	if aura and not transformed:
		aura.light_color = tint

func transform_fighter() -> void:
	transformed = not transformed
	move_speed = 10.0 if transformed else 8.0
	boost_speed = 19.0 if transformed else 15.0
	var tint := Color(1.0, 0.55, 0.06) if transformed else base_color
	if body_material:
		body_material.albedo_color = tint
		body_material.emission = tint * (0.55 if transformed else 0.12)
	var aura := get_node_or_null("Aura") as OmniLight3D
	if aura:
		aura.light_color = tint
		aura.light_energy = 3.5 if transformed else 1.5

func _physics_process(delta: float) -> void:
	anim_time += delta
	if is_instance_valid(visual_rig):
		var moving := Vector2(velocity.x, velocity.z).length() > 0.8
		visual_rig.position.y = sin(anim_time * (10.0 if moving else 3.5)) * (0.065 if moving else 0.025)
		var swing := sin(anim_time * 11.0) * (0.38 if moving else 0.035)
		if is_instance_valid(left_arm_visual):
			left_arm_visual.rotation.x = swing
		if is_instance_valid(right_arm_visual):
			right_arm_visual.rotation.x = -swing
		if is_instance_valid(left_leg_visual):
			left_leg_visual.rotation.x = -swing * 0.65
		if is_instance_valid(right_leg_visual):
			right_leg_visual.rotation.x = swing * 0.65
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	blast_cooldown = maxf(0.0, blast_cooldown - delta)
	energy = minf(100.0, energy + delta * 8.0)
	var input_dir := Vector3.ZERO
	var vertical := 0.0
	var boosting := false
	if is_player:
		input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		input_dir.z = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
		vertical = Input.get_action_strength("fly_up") - Input.get_action_strength("fly_down")
		boosting = Input.is_action_pressed("boost")
		if Input.is_action_just_pressed("attack"):
			_melee()
		if Input.is_action_just_pressed("blast"):
			_energy_blast()
	else:
		ai_timer -= delta
		if is_instance_valid(target):
			var diff: Vector3 = target.global_position - global_position
			if diff.length() > 2.7:
				input_dir = Vector3(diff.x, 0, diff.z).normalized()
			if ai_timer <= 0.0:
				ai_timer = randf_range(1.0, 2.0)
				if diff.length() < 3.2:
					_melee()
				elif randf() > 0.45:
					_energy_blast()
	var speed := boost_speed if boosting else move_speed
	var move_vec := input_dir.normalized() * speed
	velocity.x = move_vec.x
	velocity.z = move_vec.z
	velocity.y = vertical * speed
	if boosting and input_dir.length() > 0.1:
		velocity += input_dir.normalized() * 1.8
	if not is_player and is_instance_valid(target):
		var look := target.global_position
		look.y = global_position.y
		if global_position.distance_to(look) > 0.1:
			look_at(look, Vector3.UP)
	elif input_dir.length() > 0.1:
		look_at(global_position + Vector3(input_dir.x, 0, input_dir.z), Vector3.UP)
	move_and_slide()
	global_position.y = maxf(0.0, global_position.y)

func _melee() -> void:
	if attack_cooldown > 0.0 or not is_instance_valid(target):
		return
	attack_cooldown = 0.55
	var direction := (target.global_position - global_position).normalized()
	if global_position.distance_to(target.global_position) <= 3.4:
		target.take_damage(15.0 if transformed else 12.0, direction * 5.5 + Vector3.UP * 1.2)
		velocity -= direction * 2.0
	_flash(Color(1.0, 0.45, 0.12))

func _energy_blast() -> void:
	if blast_cooldown > 0.0 or energy < 20.0 or not is_instance_valid(target):
		return
	blast_cooldown = 1.4
	energy -= 20.0
	var orb := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.42 if transformed else 0.32
	sphere.height = sphere.radius * 2.0
	orb.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.75, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.5, 1.0)
	mat.emission_energy_multiplier = 5.0
	orb.material_override = mat
	get_tree().current_scene.add_child(orb)
	orb.global_position = global_position + Vector3.UP * 1.5
	var end_pos: Vector3 = target.global_position + Vector3.UP
	var tween := create_tween()
	tween.tween_property(orb, "global_position", end_pos, 0.35)
	tween.tween_callback(func():
		if is_instance_valid(target) and global_position.distance_to(target.global_position) < 24.0:
			target.take_damage(26.0 if transformed else 22.0, (target.global_position - global_position).normalized() * 7.0)
		orb.queue_free()
	)

func take_damage(amount: float, knockback: Vector3) -> void:
	health = maxf(0.0, health - amount)
	velocity += knockback
	_flash(Color(1.0, 0.08, 0.08))
	if health <= 0.0:
		health = 100.0
		global_position = Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))

func _flash(color: Color) -> void:
	var aura := get_node_or_null("Aura") as OmniLight3D
	if aura:
		aura.light_color = color
		var tween := create_tween()
		tween.tween_property(aura, "light_color", base_color, 0.35)
