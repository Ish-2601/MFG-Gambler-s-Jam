class_name EnemyList

static func monsters() -> Array[EnemyType]:
	return [
		new_type("Grunt", 1, 20, 4, 70, 1, Color.WHITE, 1.0),
		new_type("Bat", 1, 8, 2, 140, 1, Color.MEDIUM_PURPLE, 0.6),
		new_type("Brute", 4, 70, 8, 45, 4, Color.SADDLE_BROWN, 1.5),
	]

static func bosses() -> Array[EnemyType]:
	var barnaclus := new_type("Barnaclus", 0, 220, 7, 55, 15, Color.LIGHT_STEEL_BLUE, 2.0)
	barnaclus.scene = load("res://scenes/barnaclus.tscn")
	return [barnaclus]

static func new_type(display_name: String, cost: int, health: float, damage: float, speed: float, xp_value: int, color: Color, size: float) -> EnemyType:
	var type := EnemyType.new()
	type.display_name = display_name
	type.cost = cost
	type.health = health
	type.damage = damage
	type.speed = speed
	type.xp_value = xp_value
	type.color = color
	type.size = size
	return type
