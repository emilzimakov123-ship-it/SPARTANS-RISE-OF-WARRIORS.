extends Node3D

const PLAYER_SCRIPT = preload("res://Scripts/player.gd")
const ENEMY_SCRIPT = preload("res://Scripts/enemy.gd")

var player
var enemies: Array[Node3D] = []
var level := 1
var kills := 0
var hud: CanvasLayer
var level_label: Label
var message_label: Label
var health_label: Label
var touch_move := Vector2.ZERO
var touch_look := Vector2.ZERO
var move_touch_id := -1
var look_touch_id := -1
var last_look := Vector2.ZERO
var attack_button: Button
var block_button: Button

func _ready() -> void:
    _build_world()
    _spawn_player()
    _build_hud()
    _start_level()

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.48, 0.58, 0.68)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.72, 0.72)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.15
    add_child(sun)

    _make_box("Ground", Vector3(0, -0.5, 0), Vector3(42, 1, 42), Color(0.39, 0.34, 0.25))
    _make_box("North wall", Vector3(0, 1.5, -20), Vector3(42, 4, 1), Color(0.42, 0.39, 0.34))
    _make_box("South wall", Vector3(0, 1.5, 20), Vector3(42, 4, 1), Color(0.42, 0.39, 0.34))
    _make_box("East wall", Vector3(20, 1.5, 0), Vector3(1, 4, 42), Color(0.42, 0.39, 0.34))
    _make_box("West wall", Vector3(-20, 1.5, 0), Vector3(1, 4, 42), Color(0.42, 0.39, 0.34))
    for i in range(10):
        var x := -14.0 + float(i) * 3.1
        _make_box("Stone pillar", Vector3(x, 1.2, -8), Vector3(1.2, 2.4, 1.2), Color(0.48, 0.45, 0.39))
        _make_box("Stone pillar", Vector3(x, 1.2, 8), Vector3(1.2, 2.4, 1.2), Color(0.48, 0.45, 0.39))

func _make_box(n: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.95
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 0.15, 14)
    add_child(player)
    player.game = self

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(270, 90)
    hud.add_child(panel)
    var v := VBoxContainer.new()
    panel.add_child(v)
    level_label = Label.new()
    level_label.text = "УРОВЕНЬ 1 / 100"
    level_label.add_theme_font_size_override("font_size", 24)
    v.add_child(level_label)
    health_label = Label.new()
    health_label.text = "ЗДОРОВЬЕ: 100"
    v.add_child(health_label)
    message_label = Label.new()
    message_label.position = Vector2(0, 115)
    message_label.size = Vector2(1280, 55)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 28)
    hud.add_child(message_label)

    var controls := HBoxContainer.new()
    controls.anchor_left = 1.0
    controls.anchor_top = 1.0
    controls.anchor_right = 1.0
    controls.anchor_bottom = 1.0
    controls.offset_left = -310
    controls.offset_top = -115
    controls.offset_right = -20
    controls.offset_bottom = -20
    controls.alignment = BoxContainer.ALIGNMENT_END
    hud.add_child(controls)
    attack_button = _add_button(controls, "УДАР", Vector2(130, 85))
    attack_button.pressed.connect(func(): player.do_attack())
    block_button = _add_button(controls, "БЛОК", Vector2(130, 85))
    block_button.button_down.connect(func(): player.set_blocking(true))
    block_button.button_up.connect(func(): player.set_blocking(false))

    var hint := Label.new()
    hint.text = "Левая часть экрана — движение • Правая — обзор"
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.offset_left = 20
    hint.offset_top = -42
    hint.offset_right = 650
    hint.offset_bottom = -12
    hud.add_child(hint)

func _add_button(parent: Control, text_value: String, size: Vector2) -> Button:
    var b := Button.new()
    b.text = text_value
    b.custom_minimum_size = size
    b.add_theme_font_size_override("font_size", 22)
    parent.add_child(b)
    return b

func _start_level() -> void:
    for e in enemies:
        if is_instance_valid(e):
            e.queue_free()
    enemies.clear()
    kills = 0
    level_label.text = "УРОВЕНЬ %d / 100" % level
    message_label.text = "УРОВЕНЬ %d — ВЫСТОЙ ПРОТИВ ПЕРСОВ" % level
    var count := mini(1 + int((level - 1) * 0.45), 18)
    for i in range(count):
        var enemy = CharacterBody3D.new()
        enemy.set_script(ENEMY_SCRIPT)
        var angle := TAU * float(i) / float(maxi(count, 1))
        enemy.position = Vector3(sin(angle) * 8.0, 0.1, -8.0 + cos(angle) * 3.0)
        enemy.target = player
        enemy.game = self
        add_child(enemy)
        enemies.append(enemy)
    await get_tree().create_timer(2.2).timeout
    if is_instance_valid(message_label):
        message_label.text = ""

func enemy_defeated(enemy: Node) -> void:
    kills += 1
    enemies.erase(enemy)
    if enemies.is_empty():
        if level < 100:
            message_label.text = "ПОБЕДА! Следующий уровень..."
            level += 1
            await get_tree().create_timer(1.8).timeout
            _start_level()
        else:
            message_label.text = "ЛЕГЕНДА! 300 СПАРТАНЦЕВ ПОБЕДИЛИ!"

func update_health(value: float) -> void:
    health_label.text = "ЗДОРОВЬЕ: %d" % int(maxf(value, 0))
    if value <= 0:
        message_label.text = "ТЫ ПАЛ В БОЮ — ПЕРЕЗАПУСК УРОВНЯ"
        await get_tree().create_timer(1.5).timeout
        player.reset_player()
        _start_level()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_touch_id == -1:
                move_touch_id = event.index
                touch_move = Vector2.ZERO
            elif look_touch_id == -1:
                look_touch_id = event.index
                last_look = event.position
        else:
            if event.index == move_touch_id:
                move_touch_id = -1
                touch_move = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_id:
            var center := Vector2(115, get_viewport().get_visible_rect().size.y - 145)
            touch_move = (event.position - center).limit_length(85) / 85.0
        elif event.index == look_touch_id:
            var delta := event.position - last_look
            player.rotate_look(delta)
            last_look = event.position
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        player.rotate_look(event.relative)

func get_move_input() -> Vector2:
    var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    return touch_move if touch_move.length() > 0.05 else keyboard
