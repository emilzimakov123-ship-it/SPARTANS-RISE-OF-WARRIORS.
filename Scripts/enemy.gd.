extends CharacterBody3D

var target: Node3D
var game
var health := 100.0
var attack_timer := 0.0
var speed := 2.4

func _ready() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule_mesh := CapsuleMesh.new()
    capsule_mesh.radius = 0.42
    capsule_mesh.height = 1.75
    body_mesh.mesh = capsule_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.55, 0.16, 0.12)
    body_mesh.material_override = mat
    add_child(body_mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.75
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    attack_timer = maxf(0, attack_timer - delta)
    var offset: Vector3 = target.global_position - global_position
    offset.y = 0
    var distance := offset.length()
    if distance > 1.65:
        var dir := offset.normalized()
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0, 10 * delta)
        velocity.z = move_toward(velocity.z, 0, 10 * delta)
        if attack_timer <= 0:
            attack_timer = 1.4
            target.take_damage(12)
    if not is_on_floor():
        velocity.y -= 20 * delta
    else:
        velocity.y = 0
    move_and_slide()

func take_damage(amount: float) -> void:
    health -= amount
    if health <= 0:
        game.enemy_defeated(self)
        queue_free()
