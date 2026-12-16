extends VehicleBody3D
var track_points: Array = []
var target_idx := 0
var progress := 0.0
var speed := 22.0

func _physics_process(delta):
	if track_points.size() == 0:
		return
	var target = track_points[target_idx % track_points.size()]
	var to_target = target - global_position
	to_target.y = 0
	if to_target.length() < 12:
		target_idx += 1
		progress += 1
	# steering!
	var forward = -global_transform.basis.z
	var angle = forward.signed_angle_to(to_target.normalized(), Vector3.UP)
	steering = clamp(angle * 1.5, -0.5, 0.5)
	engine_force = speed
	brake = 0
	# keep on ground!
	if global_position.y < -2:
		global_position.y = 2
