extends Node2D
class_name Fighter

signal health_changed(value, maximum)
signal energy_changed(value, maximum)
signal defeated

export(String) var fighter_name = "Fighter"
export(Color) var main_color = Color(0.85, 0.25, 0.42)
export(Color) var accent_color = Color(1.0, 0.78, 0.28)
export(int) var max_health = 1000
export(int) var attack_power = 85
export(int) var defense = 65
export(float) var move_speed = 250.0

var health = 1000
var energy = 100
var vertical_speed = 0.0
var facing = 1
var blocking = false
var action_time = 0.0
var action_name = "idle"
var is_cpu = false
var floor_y = 410.0
var hit_flash = 0.0
var cooldown = 0.0
var sprite_node = null
var sprite_frames = null

const GRAVITY = 1250.0
const JUMP_SPEED = -570.0

func _ready():
    health = max_health
    _create_animated_sprite()
    set_process(true)
    update()

func _create_animated_sprite():
    sprite_frames = SpriteFrames.new()
    var animations = {
        "idle": [0],
        "walk": [1, 2],
        "jump": [3],
        "attack": [4],
        "strong": [5],
        "skill1": [6],
        "skill2": [6],
        "block": [0],
        "hurt": [7],
        "defeated": [7]
    }
    for anim in animations.keys():
        sprite_frames.add_animation(anim)
        sprite_frames.set_animation_speed(anim, 7 if anim == "walk" else 5)
        sprite_frames.set_animation_loop(anim, anim in ["idle", "walk", "block"])
        for frame_index in animations[anim]:
            var path = "res://assets/characters/%s/frames/frame_%02d.png" % [fighter_name.to_lower(), frame_index]
            if ResourceLoader.exists(path):
                sprite_frames.add_frame(anim, load(path))
    sprite_node = AnimatedSprite.new()
    sprite_node.frames = sprite_frames
    sprite_node.animation = "idle"
    sprite_node.position = Vector2(0, -205)
    sprite_node.scale = Vector2(0.43, 0.43)
    add_child(sprite_node)
    sprite_node.play("idle")

func _process(delta):
    if action_time > 0:
        action_time = max(0, action_time - delta)
        if action_time == 0 and action_name != "defeated":
            action_name = "idle"
            _play_animation("idle")
    if cooldown > 0:
        cooldown = max(0, cooldown - delta)
    if hit_flash > 0:
        hit_flash = max(0, hit_flash - delta)
    if action_name != "defeated":
        vertical_speed += GRAVITY * delta
        position.y += vertical_speed * delta
        if position.y > floor_y:
            position.y = floor_y
            vertical_speed = 0
    if sprite_node:
        sprite_node.flip_h = facing < 0
    update()

func _play_animation(name):
    if sprite_node and sprite_frames and sprite_frames.has_animation(name):
        if sprite_node.animation != name or not sprite_node.is_playing():
            sprite_node.play(name)

func move_dir(dir, delta):
    if action_time > 0 or action_name == "defeated":
        return
    position.x += dir * move_speed * delta
    position.x = clamp(position.x, 70, 890)
    if dir != 0:
        facing = sign(dir)
        action_name = "walk"
        _play_animation("walk")
    elif not blocking:
        action_name = "idle"
        _play_animation("idle")

func jump():
    if position.y >= floor_y - 1 and action_name != "defeated":
        vertical_speed = JUMP_SPEED
        action_name = "jump"
        _play_animation("jump")

func normal_attack(opponent, strong=false):
    if action_time > 0 or action_name == "defeated":
        return
    var reach = 125 if strong else 105
    if abs(opponent.position.x - position.x) <= reach and abs(opponent.position.y - position.y) < 110:
        var damage = attack_power + (35 if strong else 0)
        opponent.take_damage(damage, self)
    action_name = "strong" if strong else "attack"
    _play_animation(action_name)
    action_time = 0.42 if strong else 0.25
    energy = min(100, energy + 8)
    emit_signal("energy_changed", energy, 100)

func use_skill(opponent, skill_id):
    var cost = 25 if skill_id == 1 else 50
    if energy < cost or action_time > 0 or action_name == "defeated":
        return
    energy -= cost
    emit_signal("energy_changed", energy, 100)
    action_name = "skill1" if skill_id == 1 else "skill2"
    _play_animation(action_name)
    action_time = 0.85 if skill_id == 1 else 1.15
    var reach = 430 if skill_id == 1 else 360
    if abs(opponent.position.x - position.x) <= reach:
        var damage = 150 if skill_id == 1 else 245
        if fighter_name == "Yuki" and skill_id == 1:
            opponent.cooldown = max(opponent.cooldown, 0.8)
        opponent.take_damage(damage, self)

func take_damage(amount, attacker):
    if action_name == "defeated":
        return
    var final_damage = amount
    if blocking:
        final_damage = int(amount * 0.25)
    else:
        final_damage = max(1, amount - int(defense * 0.25))
    health = max(0, health - final_damage)
    hit_flash = 0.18
    if health > 0:
        action_name = "hurt"
        _play_animation("hurt")
        action_time = 0.18
    emit_signal("health_changed", health, max_health)
    if health <= 0:
        action_name = "defeated"
        _play_animation("defeated")
        emit_signal("defeated")

func set_block(value):
    blocking = value and action_name != "defeated"
    if blocking and action_time <= 0:
        action_name = "block"
        _play_animation("block")
    elif not blocking and action_name == "block":
        action_name = "idle"
        _play_animation("idle")

func _draw():
    # Fallback silhouette if the character frames are not found.
    if sprite_node == null:
        draw_circle(Vector2(0, -150), 28, main_color)
        draw_rect(Rect2(Vector2(-25, -120), Vector2(50, 110)), main_color)
