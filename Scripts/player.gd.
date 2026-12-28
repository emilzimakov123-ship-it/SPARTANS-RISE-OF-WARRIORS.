extends CharacterBody3D

var game
var health := 100.0
var stamina := 100.0
var blocking := false
var attack_cooldown := 0.0
var camera: Camera3D
var pitch := 0.0
var sword_area: Area3D

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.45, 0)
    camera.current = true
    add_child(camera)
    var weapon := MeshInstance3D.new()
    var blade := BoxMesh.new()
    blade.size = Vector3(0.08, 0.85, 0.12)
    weapon.mesh = blade
    weapon.position = Vector3(0.42, -0.32, -0.7)
    var metal := StandardMaterial3D.new()
    metal.albedo_color = Color(0.72, 0.76, 0.8)
    weapon.material_override = metal
    camera.add_child(weapon)

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0, attack_cooldown - delta)
    var input_vec: Vector2 = game.get_move_input()
    var direction := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
    if direction.length() > 0.05:
        velocity.x = direction.x * 5.2
        velocity.z = direction.z * 5.2
    else:
        velocity.x = move_toward(velocity.x, 0, 18 * delta)
        velocity.z = move_toward(velocity.z, 0, 18 * delta)
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = 0
    move_and_slide()

func rotate_look(delta: Vector2) -> void:
    rotate_y(-delta.x * 0.004)
    pitch = clampf(pitch - delta.y * 0.004, -1.25, 1.25)
    camera.rotation.x = pitch

func do_attack() -> void:
    if attack_cooldown > 0:
        return
    attack_cooldown = 0.55
    var best: Node3D
    var best_distance := 3.2
    for enemy in game.enemies:
        if not is_instance_valid(enemy):
            continue
        var to_enemy: Vector3 = enemy.global_position - global_position
        var distance := to_enemy.length()
        var facing := -global_transform.basis.z.dot(to_enemy.normalized())
        if distance < best_distance and facing > 0.15:
            best = enemy
            best_distance = distance
    if best:
        best.take_damage(45)

func set_blocking(value: bool) -> void:
    blocking = value

func take_damage(amount: float) -> void:
    health -= amount * (0.25 if blocking else 1.0)
    game.update_health(health)

func reset_player() -> void:
    health = 100
    global_position = Vector3(0, 0.15, 14)
    velocity = Vector3.ZERO
    game.update_health(health)
