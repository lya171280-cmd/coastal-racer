extends Node
var credits := 2000
var owned_cars := [0]
var current_car := 0
var best_lap := 0.0
var event_won := false
var upgrades := {"engine": 0, "tires": 0, "nitro": 0, "armor": 0}
var car_prices := [0, 3500, 5000, 7500]
var upgrade_effects := {"engine": 0, "tires": 0, "nitro": 0, "armor": 0}
var car_names := ["Mini Pickup", "Ravelle Tempest", "Kaiden Yukon", "Sport Sedan"]
var car_files := ["car_01_pickup.glb", "ZF_Car_07_Ravelle_Tempest.glb", "ZF_Car_36_Kaiden_Yukon.glb", "car_oga_sedan.glb"]

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("save", "credits", credits)
	cfg.set_value("save", "owned", owned_cars)
	cfg.set_value("save", "car", current_car)
	cfg.set_value("save", "best_lap", best_lap)
	cfg.set_value("save", "won", event_won)
	cfg.set_value("save", "upgrades", upgrades)
	cfg.save("user://savegame.cfg")

func load_game():
	var cfg = ConfigFile.new()
	if cfg.load("user://savegame.cfg") == OK:
		credits = cfg.get_value("save", "credits", 2000)
		owned_cars = cfg.get_value("save", "owned", [0])
		current_car = cfg.get_value("save", "car", 0)
		best_lap = cfg.get_value("save", "best_lap", 0.0)
		event_won = cfg.get_value("save", "won", false)
		upgrades = cfg.get_value("save", "upgrades", upgrades)
