extends Control
class_name VirtualJoystick
## Virtueller Joystick (links unten). Touch-Drag steuert die Laufrichtung.
## Gibt einen Vector2 im Bereich [-1, 1] aus. Funktioniert auch mit Maus
## (zum Testen am PC), weil emulate_touch_from_mouse aktiv ist.

signal direction_changed(dir: Vector2)

const RADIUS := 70.0
const KNOB_RADIUS := 30.0

var direction := Vector2.ZERO
var _touch_id := -1
var _center := Vector2.ZERO

@onready var _base: Control = $Base
@onready var _knob: Control = $Base/Knob

func _ready() -> void:
	_center = _base.position + _base.size / 2.0
	_update_knob()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_id == -1:
			_touch_id = event.index
			_update_from_position(event.position)
		elif not event.pressed and event.index == _touch_id:
			_touch_id = -1
			direction = Vector2.ZERO
			_update_knob()
			direction_changed.emit(direction)
	elif event is InputEventScreenDrag:
		if event.index == _touch_id:
			_update_from_position(event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _touch_id == -1:
				_touch_id = 0
				_update_from_position(event.position)
			elif not event.pressed and _touch_id == 0:
				_touch_id = -1
				direction = Vector2.ZERO
				_update_knob()
				direction_changed.emit(direction)
	elif event is InputEventMouseMotion:
		if _touch_id == 0:
			_update_from_position(event.position)

func _update_from_position(pos: Vector2) -> void:
	var offset := pos - _center
	if offset.length() > RADIUS:
		offset = offset.normalized() * RADIUS
	direction = offset / RADIUS
	_knob.position = _base.size / 2.0 - Vector2(KNOB_RADIUS, KNOB_RADIUS) + offset
	direction_changed.emit(direction)

func _update_knob() -> void:
	_knob.position = _base.size / 2.0 - Vector2(KNOB_RADIUS, KNOB_RADIUS)
