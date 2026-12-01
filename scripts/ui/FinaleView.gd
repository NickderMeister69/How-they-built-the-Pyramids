class_name FinaleView
extends Control
## Schluss [V v2 75:00–75:30]: Das Lager ist leer, das Mutterschiff fliegt über die Spitze und verschwindet im Himmel.
## Kamera schaut vom Lager auf die Pyramide, unten erscheint „Und so haben sie die Pyramiden gebaut.“
## Danach geht es zurück ins Spiel (die Welt bleibt begehbar). [Esc] überspringt.

var world: World
var hud: HUD
var _cam: Camera3D
var _caption: Label
var _t := 0.0
const LENGTH := 13.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	hud.set_menu(true)
	hud._root.visible = false
	var c: Vector3 = world.state.layout.center
	var apex := c + Vector3(0, world.state.layout.layers * Cfg.BRICK, 0)
	_cam = Camera3D.new()
	_cam.fov = 60.0
	world.add_child(_cam)
	_cam.global_position = Vector3(c.x + 70.0, 12.0, WorldState.CAMP_Z - 40.0)
	_cam.make_current()
	if world.mothership == null:
		world.mothership = Mothership.new()
		world.add_child(world.mothership)
		world.mothership.global_position = Vector3(0, 55, WorldState.CAMP_Z)
	world.mothership.depart(apex)
	_cam.look_at(_look_point())
	_caption = Ui.outlined("Und so haben sie die Pyramiden gebaut.", 34)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Ui.anchor(_caption, 0.5, 1, Vector2(-600, -190))
	_caption.custom_minimum_size = Vector2(1200, 0)
	_caption.modulate.a = 0.0
	add_child(_caption)
	var tw := create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(_caption, "modulate:a", 1.0, 1.5)

func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(world.mothership):
		_cam.look_at(_look_point())
	if _t >= LENGTH:
		close()

## Blick zwischen Pyramidenspitze und Schiff, damit beide im Bild bleiben.
func _look_point() -> Vector3:
	var c: Vector3 = world.state.layout.center
	var apex := c + Vector3(0, world.state.layout.layers * Cfg.BRICK * 0.6, 0)
	if not is_instance_valid(world.mothership):
		return apex
	return apex.lerp(world.mothership.global_position, 0.35)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	if not is_inside_tree():
		return
	if world.local_player and world.local_player.camera:
		world.local_player.camera.make_current()
	_cam.queue_free()
	hud._root.visible = true
	hud.set_menu(false)
	queue_free()
