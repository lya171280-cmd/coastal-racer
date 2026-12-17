extends VehicleBody3D
class_name VehicleController

@export var engine_force_max := 280.0
@export var brake_force_max := 40.0
@export var steer_max := 0.55
@export var nitro_boost := 1.6
@export var handbrake_force := 60.0

var steer_input := 0.0
var accel_input := 0.0
var brake_input := 0.0
var handbrake_active := false
var nitro_active := false
var nitro_amount := 100.0
var condition := 100.0
var speed_kmh := 0.0
var wheel_radius := 0.42

func _physics_process(delta):
	speed_kmh = linear_velocity.length() * 3.6
	# steering smoothing (weighty feel!)
	var target_steer = steer_input * steer_max
	steering = lerp(steering, target_steer, delta * 4.0)
	# engine + nitro!
	var force = engine_force_max * accel_input
	if nitro_active and nitro_amount > 0 and accel_input > 0:
		force *= nitro_boost
		nitro_amount = max(0, nitro_amount - 25 * delta)
	else:
		nitro_amount = min(100, nitro_amount + 8 * delta)
	engine_force = force
	# brakes + handbrake!
	brake = brake_force_max * brake_input
	if handbrake_active:
		brake = handbrake_force
	# speed cap (arcade-realistic!)!
	if speed_kmh > 210:
		engine_force = 0
	# condition effect (damaged = slower!)!
	if condition < 30:
		engine_force *= 0.7

func apply_touch(s: float, a: float, b: float, hb: bool, nb: bool):
	steer_input = s
	accel_input = a
	brake_input = b
	handbrake_active = hb
	nitro_active = nb

func take_damage(amount: float):
	condition = max(0, condition - amount)
