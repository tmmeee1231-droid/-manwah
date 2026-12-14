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

func transform_fighter() -> void:
	transformed = not transformed
	move_speed = 10.0 if transformed else 8.0
	boost_speed = 19.0 if transformed else 15.0
	var body := get_node_or_null("BodyMesh") as MeshInstance3D
	var aura := get_node_or_null("Aura") as OmniLight3D
	var tint := Color(1.0, 0.55, 0.06) if transformed else base_color
	if body and body.material_override is StandardMaterial3D:
		var mat := body.material_override as StandardMaterial3D
		mat.albedo_color = tint
		mat.emission = tint * (0.55 if transformed else 0.18)
	if aura:
		aura.light_color = tint
		aura.light_energy = 3.5 if transformed else 1.5

func _physics_process(delta: float) -> void:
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
	if global_position.distance_to(target.global_position) <= 3.0:
		target.take_damage(12.0, (target.global_position - global_position).normalized() * 4.0)
	_flash(Color(1.0, 0.45, 0.12))

func _energy_blast() -> void:
	if blast_cooldown > 0.0 or energy < 20.0 or not is_instance_valid(target):
		return
	blast_cooldown = 1.4
	energy -= 20.0
	var orb := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.38
	sphere.height = 0.76
	orb.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.75, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.5, 1.0)
	mat.emission_energy_multiplier = 4.0
	orb.material_override = mat
	get_tree().current_scene.add_child(orb)
	orb.global_position = global_position + Vector3.UP * 1.2
	var end_pos: Vector3 = target.global_position + Vector3.UP
	var tween := create_tween()
	tween.tween_property(orb, "global_position", end_pos, 0.35)
	tween.tween_callback(func():
		if is_instance_valid(target) and global_position.distance_to(target.global_position) < 24.0:
			target.take_damage(22.0, (target.global_position - global_position).normalized() * 7.0)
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
		tween.tween_property(aura, "light_color", Color(0.08, 0.35, 1.0), 0.35)
