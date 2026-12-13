class_name EnemyList

static func monsters() -> Array[EnemyType]:
	var grunt := new_type("Grunt", 1, 20, 4, 70, 1, Color.WHITE, 1.0)
	grunt.scene = load("res://scenes/grunt.tscn")
	grunt.summary = "Walks up and slashes him"
	grunt.description = "The Demon Lord's basic foot soldier. Walks straight at the hero and slashes him up close. Cheap, steady and easy to plan with."
	var bat := new_type("Bat", 1, 8, 3, 140, 1, Color.WHITE, 0.6)
	bat.scene = load("res://scenes/bat.tscn")
	bat.summary = "Dives in, bites, flies off"
	bat.description = "Flies in fast, then DIVES straight through him for a quick bite and loops away to try again. Fragile: one slash kills it."
	var jellyfish := new_type("Jellyfish", 2, 12, 2, 60, 2, Color.WHITE, 1.0)
	jellyfish.scene = load("res://scenes/jellyfish.tscn")
	jellyfish.poison = true
	jellyfish.summary = "Stinging ring poisons him"
	jellyfish.description = "Drifts close and lets out a stinging RING around itself. If he's inside it, he gets POISONED: he turns green and keeps losing health for 3 seconds."
	var eyeball := new_type("Eyeball", 2, 15, 3, 200, 2, Color.WHITE, 1.0)
	eyeball.scene = load("res://scenes/eyeball.tscn")
	eyeball.summary = "Shoots him from far away"
	eyeball.description = "Keeps its distance and SHOOTS eye bolts at him. He has to chase it down, which drags him away from your other monsters."
	var slime := new_type("Slime", 3, 30, 6, 110, 2, Color.WHITE, 1.0)
	slime.scene = load("res://scenes/slime.tscn")
	slime.summary = "Body-slams, splits in two"
	slime.description = "Hops toward him and BODY-SLAMS everything around it when it lands. When it dies, it SPLITS into two small slimes, so one Slime is really three fights."
	var brute := new_type("Brute", 4, 70, 10, 45, 4, Color.WHITE, 1.5)
	brute.scene = load("res://scenes/brute.tscn")
	brute.summary = "Slow, huge ground pound"
	brute.description = "Big, slow and very tough. It stops, winds up (watch the red circle) and POUNDS the ground for big damage. He can dodge it if he's quick."
	return [grunt, bat, jellyfish, eyeball, slime, brute]

static func icon(type: EnemyType) -> Texture2D:
	var scene: PackedScene = type.scene if type.scene != null else load("res://scenes/enemy.tscn")
	var enemy := scene.instantiate()
	var sprite: Sprite2D = enemy.get_node("Sprite2D")
	var frame_size := sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)
	var frame := Rect2(Vector2.ZERO, frame_size)
	var used := sprite.texture.get_image().get_region(frame).get_used_rect()
	var atlas := AtlasTexture.new()
	atlas.atlas = sprite.texture
	atlas.region = Rect2(used) if used.has_area() else frame
	enemy.free()
	return atlas

static func bosses() -> Array[EnemyType]:
	var barnaclus := new_boss("Barnaclus", "res://scenes/barnaclus_knight.tscn", "res://Assets/Portraits/Barnaclus/barnaclus_default.png", 600, 55, Color.WHITE, 2.0)
	barnaclus.portrait_happy = load("res://Assets/Portraits/Barnaclus/barnaclus_happy.png")
	barnaclus.portrait_spooked = load("res://Assets/Portraits/Barnaclus/barnaclus_spooked.png")
	barnaclus.intro_line = "Barnaclus: \"Hah! THIS is the hero?\nI'll flatten him before he lifts that little sword.\""
	barnaclus.victory_line = "Barnaclus: \"Too easy!\nTell the Demon Lord to send me a real challenge.\""
	barnaclus.defeat_line = "Barnaclus: \"W-wait! Nobody said he could\nhit THAT hard!\""

	var enraged := new_boss("Enraged Barnaclus", "res://scenes/barnaclus_enraged.tscn", "res://Assets/Bosses/barnaclus_blue_portrait.png", 1050, 65, Color.WHITE, 2.2)
	enraged.intro_line = "Barnaclus: \"You again?! I've been training too, you know.\nThis time I'm not holding back!\""
	enraged.victory_line = "Barnaclus: \"HA! Who's the weakling now?\""
	enraged.defeat_line = "Barnaclus: \"Twice?! How is he getting\nso strong so fast?!\""

	var unleashed := new_boss("Barnaclus Unleashed", "res://scenes/barnaclus_unleashed.tscn", "res://Assets/Bosses/barnaclus_yellow_portrait.png", 1750, 75, Color.WHITE, 2.2)
	unleashed.intro_line = "Barnaclus: \"The Demon Lord gave me ALL his power.\nNo more games, hero. This ends now!\""
	unleashed.victory_line = "Barnaclus: \"It's over. Go tell the Demon Lord\nhis little hero is finished.\""
	unleashed.defeat_line = "Barnaclus: \"*sniff* ...I had ALL the Demon Lord's power...\nAnd I still lost to that little sword...\nTh-this isn't fair! *sob*\""
	unleashed.portrait_spooked = load("res://Assets/Bosses/barnaclus_crying.png")
	return [barnaclus, enraged, unleashed]

static func new_boss(display_name: String, scene_path: String, portrait_path: String, health: float, speed: float, color: Color, size: float) -> EnemyType:
	var boss := new_type(display_name, 0, health, 3, speed, 15, color, size)
	boss.scene = load(scene_path)
	boss.portrait = load(portrait_path)
	boss.portrait_happy = boss.portrait
	boss.portrait_spooked = boss.portrait
	return boss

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
