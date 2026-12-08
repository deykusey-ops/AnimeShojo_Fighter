extends Node2D

const FighterScript = preload("res://scripts/fighter.gd")
var player
var cpu
var selected_name = "Akira"
var timer_value = 99
var round_over = false
var cpu_think = 0.0
var cpu_block_time = 0.0
var message = "¡PREPÁRATE!"
var message_time = 2.0
var ui
var health_player
var health_cpu
var energy_player
var energy_cpu
var timer_label
var message_label
var controls = {}
var held_left = false
var held_right = false
var held_block = false

func _ready():
    randomize()
    var stage = Node2D.new()
    stage.set_script(load("res://scripts/stage.gd"))
    add_child(stage)
    _create_fighters()
    _build_ui()
    _refresh_ui()
    set_process(true)

func _build_background():
    var bg = ColorRect.new()
    bg.color = Color(0.13, 0.10, 0.23)
    bg.rect_position = Vector2.ZERO
    bg.rect_size = Vector2(960, 540)
    var canvas = CanvasLayer.new()
    add_child(canvas)
    canvas.add_child(bg)
    var deco = Node2D.new()
    add_child(deco)
    for i in range(14):
        var x = 35 + i * 70
        var petal = Polygon2D.new()
        petal.polygon = PoolVector2Array([Vector2(0,0), Vector2(9,-5), Vector2(17,0), Vector2(9,5)])
        petal.position = Vector2(x, 90 + (i % 3) * 35)
        petal.color = Color(1, 0.65, 0.82, 0.65)
        deco.add_child(petal)
    var ground = ColorRect.new()
    ground.color = Color(0.19, 0.13, 0.25)
    ground.rect_position = Vector2(0, 420)
    ground.rect_size = Vector2(960, 120)
    canvas.add_child(ground)
    var line = ColorRect.new()
    line.color = Color(0.91, 0.57, 0.78)
    line.rect_position = Vector2(0, 416)
    line.rect_size = Vector2(960, 4)
    canvas.add_child(line)

func _create_fighters():
    player = FighterScript.new()
    player.fighter_name = "Akira"
    player.main_color = Color(0.76, 0.15, 0.28)
    player.accent_color = Color(1.0, 0.73, 0.25)
    player.attack_power = 85
    player.defense = 65
    player.position = Vector2(270, 410)
    player.floor_y = 410
    add_child(player)

    cpu = FighterScript.new()
    cpu.fighter_name = "Yuki"
    cpu.main_color = Color(0.30, 0.66, 0.92)
    cpu.accent_color = Color(0.78, 0.94, 1.0)
    cpu.attack_power = 75
    cpu.defense = 85
    cpu.move_speed = 205
    cpu.position = Vector2(690, 410)
    cpu.floor_y = 410
    cpu.facing = -1
    cpu.is_cpu = true
    add_child(cpu)

    player.connect("health_changed", self, "_on_health_changed")
    cpu.connect("health_changed", self, "_on_health_changed")
    player.connect("defeated", self, "_on_defeated")
    cpu.connect("defeated", self, "_on_defeated")

func _build_ui():
    ui = CanvasLayer.new()
    add_child(ui)

    var title = _label("ANIME SHOJO FIGHTERS", Vector2(330, 12), Vector2(300, 28), 20)
    ui.add_child(title)

    health_player = _bar(Vector2(28, 48), Color(0.9, 0.22, 0.38))
    health_cpu = _bar(Vector2(632, 48), Color(0.25, 0.68, 0.95))
    energy_player = _bar(Vector2(28, 77), Color(1.0, 0.72, 0.22))
    energy_cpu = _bar(Vector2(632, 77), Color(0.65, 0.88, 1.0))
    ui.add_child(health_player)
    ui.add_child(health_cpu)
    ui.add_child(energy_player)
    ui.add_child(energy_cpu)

    var name1 = _label("AKIRA", Vector2(28, 20), Vector2(150, 24), 18)
    var name2 = _label("YUKI  CPU", Vector2(782, 20), Vector2(150, 24), 18)
    ui.add_child(name1)
    ui.add_child(name2)

    timer_label = _label("99", Vector2(455, 45), Vector2(50, 40), 30)
    timer_label.align = Label.ALIGN_CENTER
    ui.add_child(timer_label)

    message_label = _label(message, Vector2(300, 130), Vector2(360, 48), 28)
    message_label.align = Label.ALIGN_CENTER
    ui.add_child(message_label)

    _make_button("◀", Vector2(24, 445), Vector2(76, 70), "left")
    _make_button("▶", Vector2(108, 445), Vector2(76, 70), "right")
    _make_button("SALTO", Vector2(192, 445), Vector2(82, 70), "jump")
    _make_button("GOLPE", Vector2(620, 445), Vector2(78, 70), "attack")
    _make_button("FUERTE", Vector2(704, 445), Vector2(78, 70), "strong")
    _make_button("DEF", Vector2(788, 445), Vector2(70, 70), "block")
    _make_button("FUEGO / HIELO", Vector2(620, 365), Vector2(112, 60), "skill1")
    _make_button("ULTIMATE", Vector2(742, 365), Vector2(112, 60), "skill2")
    _make_button("REINICIAR", Vector2(850, 12), Vector2(100, 32), "restart")

func _label(text_value, pos, size, font_size):
    var label = Label.new()
    label.text = text_value
    label.rect_position = pos
    label.rect_size = size
    label.add_color_override("font_color", Color(1, 0.94, 0.98))
    return label

func _bar(pos, color):
    var bar = ProgressBar.new()
    bar.rect_position = pos
    bar.rect_size = Vector2(300, 18)
    bar.min_value = 0
    bar.max_value = 1000 if pos.x < 100 else 1000
    bar.value = 1000
    bar.show_percentage = false
    bar.add_color_override("font_color", Color(1,1,1))
    bar.modulate = color
    return bar

func _make_button(text_value, pos, size, action):
    var button = Button.new()
    button.text = text_value
    button.rect_position = pos
    button.rect_size = size
    button.focus_mode = Control.FOCUS_NONE
    button.add_color_override("font_color", Color(1,1,1))
    button.add_color_override("font_color_hover", Color(1,0.85,0.95))
    button.connect("button_down", self, "_button_down", [action])
    button.connect("button_up", self, "_button_up", [action])
    ui.add_child(button)
    controls[action] = button

func _button_down(action):
    if round_over:
        return
    match action:
        "left": held_left = true
        "right": held_right = true
        "block":
            held_block = true
            player.set_block(true)
        "jump": player.jump()
        "attack": player.normal_attack(cpu, false)
        "strong": player.normal_attack(cpu, true)
        "skill1": player.use_skill(cpu, 1)
        "skill2": player.use_skill(cpu, 2)
        "restart": _restart()

func _button_up(action):
    match action:
        "left": held_left = false
        "right": held_right = false
        "block":
            held_block = false
            player.set_block(false)

func _process(delta):
    if round_over:
        return
    if message_time > 0:
        message_time -= delta
        if message_time <= 0:
            message_label.text = ""
    timer_value -= delta
    if timer_value <= 0:
        timer_value = 0
        round_over = true
        message_label.text = "¡TIEMPO!"
    timer_label.text = str(int(ceil(timer_value)))

    var dir = 0
    if held_left or Input.is_action_pressed("move_left"):
        dir -= 1
    if held_right or Input.is_action_pressed("move_right"):
        dir += 1
    player.move_dir(dir, delta)
    player.set_block(held_block or Input.is_action_pressed("block"))

    if Input.is_action_just_pressed("jump"):
        player.jump()
    if Input.is_action_just_pressed("attack"):
        player.normal_attack(cpu, false)
    if Input.is_action_just_pressed("strong_attack"):
        player.normal_attack(cpu, true)
    if Input.is_action_just_pressed("skill_one"):
        player.use_skill(cpu, 1)
    if Input.is_action_just_pressed("skill_two"):
        player.use_skill(cpu, 2)

    _cpu_update(delta)
    _face_each_other()
    _refresh_ui()

func _cpu_update(delta):
    if cpu.action_name == "defeated":
        return
    if cpu.cooldown > 0:
        cpu.move_dir(0, delta)
        return
    cpu_think -= delta
    if cpu_think > 0:
        return
    cpu_think = rand_range(0.25, 0.65)
    var distance = player.position.x - cpu.position.x
    if abs(distance) > 145:
        cpu.move_dir(sign(distance), delta * 8)
        cpu.set_block(false)
    else:
        var choice = randi() % 100
        if choice < 18:
            cpu.set_block(true)
        elif choice < 55:
            cpu.set_block(false)
            cpu.normal_attack(player, choice < 32)
        elif choice < 78 and cpu.energy >= 25:
            cpu.set_block(false)
            cpu.use_skill(player, 1)
        elif cpu.energy >= 50:
            cpu.set_block(false)
            cpu.use_skill(player, 2)

func _face_each_other():
    if player.position.x < cpu.position.x:
        player.facing = 1
        cpu.facing = -1
    else:
        player.facing = -1
        cpu.facing = 1

func _refresh_ui():
    health_player.value = player.health
    health_cpu.value = cpu.health
    energy_player.value = player.energy * 10
    energy_cpu.value = cpu.energy * 10

func _on_health_changed(value, maximum):
    _refresh_ui()

func _on_defeated():
    round_over = true
    if player.health <= 0:
        message_label.text = "YUKI GANA"
    else:
        message_label.text = "¡AKIRA GANA!"

func _restart():
    get_tree().reload_current_scene()
