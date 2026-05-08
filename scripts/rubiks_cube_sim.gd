extends Node3D

const GRID := [-1, 0, 1]
const SPACING := 1.05
const CUBIE_SIZE := 0.95
const TURN_TIME := 0.2

const FACE_COLORS := {
	"R": Color(0.85, 0.1, 0.1),
	"L": Color(1.0, 0.5, 0.0),
	"U": Color(1.0, 1.0, 1.0),
	"D": Color(1.0, 0.95, 0.1),
	"F": Color(0.1, 0.7, 0.2),
	"B": Color(0.1, 0.25, 0.85),
	"I": Color(0.06, 0.06, 0.06)
}

var cubies: Array[Node3D] = []
var move_queue: Array[String] = []
var move_history: Array[String] = []
var is_turning := false
var solving := false
var scramble_count := 25

@onready var cube_root: Node3D = $CubeRoot
@onready var camera_pivot: Node3D = $CameraPivot
@onready var status_label: Label = $UI/Margin/VBox/Status
@onready var move_input: LineEdit = $UI/Margin/VBox/HBox/MoveInput

func _ready() -> void:
	_build_cube()
	_update_status()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE)
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * 0.005)
		camera_pivot.rotate_x(-event.relative.y * 0.005)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.2, 1.2)
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_cube() -> void:
	for x in GRID:
		for y in GRID:
			for z in GRID:
				var cubie := MeshInstance3D.new()
				cubie.mesh = BoxMesh.new()
				(cubie.mesh as BoxMesh).size = Vector3.ONE * CUBIE_SIZE
				cubie.material_override = _make_cubie_material(x, y, z)
				cubie.position = Vector3(x, y, z) * SPACING
				cubie.set_meta("grid", Vector3i(x, y, z))
				cube_root.add_child(cubie)
				cubies.append(cubie)

func _make_cubie_material(x: int, y: int, z: int) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var albedo := FACE_COLORS["I"]
	if x == 1:
		albedo = FACE_COLORS["R"]
	elif x == -1:
		albedo = FACE_COLORS["L"]
	elif y == 1:
		albedo = FACE_COLORS["U"]
	elif y == -1:
		albedo = FACE_COLORS["D"]
	elif z == 1:
		albedo = FACE_COLORS["F"]
	elif z == -1:
		albedo = FACE_COLORS["B"]
	mat.albedo_color = albedo
	mat.roughness = 0.25
	mat.metallic = 0.0
	return mat

func queue_move(move: String, remember := true) -> void:
	move = move.strip_edges().to_upper()
	if move == "":
		return
	if not ["R","L","U","D","F","B","R'","L'","U'","D'","F'","B'","R2","L2","U2","D2","F2","B2"].has(move):
		status_label.text = "Invalid move: %s" % move
		return
	if remember and not solving:
		move_history.append(move)
	move_queue.append(move)
	_process_next_move()

func _process_next_move() -> void:
	if is_turning or move_queue.is_empty():
		return
	is_turning = true
	var mv := move_queue.pop_front()
	await _apply_turn(mv)
	is_turning = false
	if move_queue.is_empty() and solving:
		solving = false
		status_label.text = "Solved replayed from history."
	_process_next_move()

func _apply_turn(move: String) -> void:
	var face := move[0]
	var suffix := ""
	if move.length() > 1:
		suffix = move.substr(1)
	var turns := 1
	var clockwise := true
	if suffix == "'":
		clockwise = false
	elif suffix == "2":
		turns = 2

	for i in turns:
		await _turn_face(face, clockwise)

func _turn_face(face: String, clockwise: bool) -> void:
	var layer_nodes: Array[Node3D] = []
	for cubie in cubies:
		var g: Vector3i = cubie.get_meta("grid")
		if (face == "R" and g.x == 1) or (face == "L" and g.x == -1) or (face == "U" and g.y == 1) or (face == "D" and g.y == -1) or (face == "F" and g.z == 1) or (face == "B" and g.z == -1):
			layer_nodes.append(cubie)

	var pivot := Node3D.new()
	cube_root.add_child(pivot)
	for c in layer_nodes:
		c.reparent(pivot)

	var axis := Vector3.ZERO
	var signed := clockwise
	if face == "R" or face == "L":
		axis = Vector3.RIGHT
		if face == "L":
			signed = not signed
	elif face == "U" or face == "D":
		axis = Vector3.UP
		if face == "D":
			signed = not signed
	else:
		axis = Vector3.FORWARD
		if face == "B":
			signed = not signed

	var angle := -PI * 0.5 if signed else PI * 0.5
	var tween := create_tween()
	tween.tween_property(pivot, "rotation", pivot.rotation + axis * angle, TURN_TIME)
	await tween.finished

	for c in layer_nodes:
		c.reparent(cube_root)
		var g: Vector3i = c.get_meta("grid")
		c.set_meta("grid", _rotate_grid(g, face, clockwise))
		var ng: Vector3i = c.get_meta("grid")
		c.position = Vector3(ng.x, ng.y, ng.z) * SPACING
		c.rotation = Vector3.ZERO
	pivot.queue_free()

func _rotate_grid(g: Vector3i, face: String, clockwise: bool) -> Vector3i:
	var x := g.x
	var y := g.y
	var z := g.z
	match face:
		"R", "L":
			return Vector3i(x, -z if clockwise else z, y if clockwise else -y)
		"U", "D":
			return Vector3i(z if clockwise else -z, y, -x if clockwise else x)
		_:
			return Vector3i(-y if clockwise else y, x if clockwise else -x, z)

func _inverse_move(move: String) -> String:
	if move.ends_with("2"):
		return move
	if move.ends_with("'"):
		return move.trim_suffix("'")
	return move + "'"

func _update_status() -> void:
	status_label.text = "Moves: %d | Drag LMB to orbit | ESC releases mouse" % move_history.size()

func _on_apply_pressed() -> void:
	queue_move(move_input.text)
	move_input.clear()
	_update_status()

func _on_scramble_pressed() -> void:
	if is_turning:
		return
	var faces := ["R","L","U","D","F","B"]
	var suff := ["","'","2"]
	for i in scramble_count:
		var m := faces[randi() % faces.size()] + suff[randi() % suff.size()]
		queue_move(m)
	status_label.text = "Scrambling..."

func _on_solve_pressed() -> void:
	if move_history.is_empty() or is_turning:
		return
	solving = true
	for i in range(move_history.size() - 1, -1, -1):
		move_queue.append(_inverse_move(move_history[i]))
	move_history.clear()
	_process_next_move()

func _on_preset_move_pressed(move: String) -> void:
	queue_move(move)
	_update_status()
