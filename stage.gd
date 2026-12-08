extends Node2D

var petals = []

func _ready():
    for i in range(28):
        petals.append({
            "pos": Vector2(rand_range(0, 960), rand_range(20, 400)),
            "speed": rand_range(18, 55),
            "drift": rand_range(-25, 25),
            "size": rand_range(2.0, 5.0)
        })
    set_process(true)

func _process(delta):
    for p in petals:
        p.pos.x += p.drift * delta
        p.pos.y += p.speed * delta
        if p.pos.y > 425:
            p.pos.y = -10
            p.pos.x = rand_range(0, 960)
    update()

func _draw():
    draw_rect(Rect2(0, 0, 960, 540), Color(0.08, 0.07, 0.20))
    # Moon and night sky
    draw_circle(Vector2(760, 105), 58, Color(0.95, 0.91, 0.92))
    draw_circle(Vector2(780, 88), 58, Color(0.08, 0.07, 0.20))
    for i in range(35):
        var x = fposmod(i * 83, 960)
        var y = fposmod(i * 47, 220)
        draw_circle(Vector2(x, y), 1.4, Color(1, 0.88, 0.95, 0.75))
    # Distant mountain
    draw_colored_polygon(PoolVector2Array([Vector2(560,260),Vector2(700,100),Vector2(840,260)]), Color(0.17,0.20,0.36))
    # Pagoda silhouette
    for level in range(4):
        var y = 160 + level * 48
        var width = 190 - level * 32
        draw_colored_polygon(PoolVector2Array([
            Vector2(480-width/2,y+22), Vector2(480,y), Vector2(480+width/2,y+22),
            Vector2(480+width/2-12,y+27), Vector2(480-width/2+12,y+27)
        ]), Color(0.20,0.12,0.25))
        draw_rect(Rect2(480-width/2+18,y+27,width-36,40), Color(0.28,0.15,0.25))
        draw_rect(Rect2(480-width/2+35,y+38,width-70,18), Color(0.85,0.48,0.34,0.65))
    # Cherry blossom canopy
    for i in range(18):
        draw_circle(Vector2(25 + i*28, 160 + sin(i*0.8)*24), 27, Color(0.57,0.20,0.43,0.78))
        draw_circle(Vector2(25 + i*28, 150 + sin(i*0.8)*24), 16, Color(0.95,0.48,0.70,0.72))
    # Stage floor
    draw_rect(Rect2(0, 420, 960, 120), Color(0.20,0.14,0.25))
    draw_line(Vector2(0,420),Vector2(960,420),Color(0.96,0.60,0.80),3)
    for i in range(12):
        draw_line(Vector2(i*90,420),Vector2(i*90-50,540),Color(0.45,0.31,0.48,0.6),1)
    for p in petals:
        draw_circle(p.pos, p.size, Color(1.0,0.67,0.82,0.85))
