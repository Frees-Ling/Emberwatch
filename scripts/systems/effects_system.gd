extends Node2D
var particles: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var labels: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var reduced_motion := false

func burst(p: Vector2, color: Color, count: int = 8) -> void:
	for i in range(mini(count, 320 - particles.size())):
		particles.append({"p": p, "v": Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(45, 150), "life": 0.45, "max": 0.45, "color": color})

func ring(p: Vector2, radius: float, color: Color) -> void:
	if rings.size() < 32:
		rings.append({"p": p, "r": radius, "life": 0.45, "color": color})

func text(p: Vector2, value: String, color: Color) -> void:
	if labels.size() < 60:
		labels.append({"p": p, "value": value, "color": color, "life": 0.7})

func tick(dt: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		particles[i].p += particles[i].v * dt
		particles[i].v *= exp(-4 * dt)
		particles[i].life -= dt
		if particles[i].life <= 0:
			particles.remove_at(i)
	for i in range(rings.size() - 1, -1, -1):
		rings[i].life -= dt
		if rings[i].life <= 0:
			rings.remove_at(i)
	for i in range(labels.size() - 1, -1, -1):
		labels[i].p.y -= 30 * dt
		labels[i].life -= dt
		if labels[i].life <= 0:
			labels.remove_at(i)
	queue_redraw()

func clear() -> void:
	particles.clear()
	rings.clear()
	labels.clear()
	queue_redraw()

func _draw() -> void:
	if not reduced_motion:
		for particle in particles:
			var c: Color = particle.color
			c.a = particle.life / particle.max
			draw_circle(particle.p, 2.5, c)
	for effect in rings:
		var c: Color = effect.color
		c.a = effect.life / 0.45
		draw_arc(effect.p, effect.r * (1 - effect.life / 0.6), 0, TAU, 48, c, 3, true)
	for item in labels:
		var c: Color = item.color
		c.a = minf(1, item.life * 2)
		draw_string(ThemeDB.fallback_font, item.p, item.value, HORIZONTAL_ALIGNMENT_CENTER, -1, 17, c)
