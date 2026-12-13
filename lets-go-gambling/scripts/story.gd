class_name Story

const HERO := preload("res://Assets/Portraits/Hero/profileherodude.png")
const HERO_HAPPY := preload("res://Assets/Portraits/Hero/profileherodudehappy.png")
const HERO_BLUSH := preload("res://Assets/Portraits/Hero/profileherodudeblush.png")
const DEMON := preload("res://Assets/Portraits/Demon/mcdialogue.png")
const DEMON_SMILE := preload("res://Assets/Portraits/Demon/mcdialoguesmile.png")
const DEMON_BLUSH := preload("res://Assets/Portraits/Demon/mcdialogueblush.png")
const DEMON_SCARED := preload("res://Assets/Portraits/Demon/mcdialoguescared.png")

const HERO_HURT_LINES := [
	"Hero: \"Ow... these monsters are getting tougher.\"",
	"Hero: \"That was close. I need to train harder.\"",
	"Hero: \"*pant* ...Okay. I'm still standing.\"",
]

const HERO_EASY_LINES := [
	"Hero: \"Ha! Is that all the Demon Lord has?\"",
	"Hero: \"That was easy. Too easy...\"",
	"Hero: \"Barely broke a sweat!\"",
]

const HERO_BOSS_LINES := [
	"Hero: \"I... I actually won! I'd better keep getting stronger.\"",
	"Hero: \"He came back even stronger. But so did I!\"",
]

const INTRO := [
	["The Demon Lord's Orders", "A hero is marching on the Demon Lord's castle.\nAs his second-in-command, stopping him is YOUR job.", "Next", HERO],
	["A Small Problem", "You've watched the hero fight.\nYou've watched him smile.\n...You might have a tiny, completely meaningless crush on him.", "Next", HERO_HAPPY],
	["It's Not Like You Care!", "Send in waves of monsters, and make them hurt.\nGo too easy, and the Demon Lord gets suspicious.\nGo too hard, and the hero dies.", "Next", DEMON_BLUSH],
	["The Plan", "Keep him alive. Make him stronger.\nEvery 5 waves the Demon Lord sends a boss himself,\nso the hero had better be ready. Not that you're worried.", "How to play", DEMON],
]

const HOW_TO_PLAY := [
	["How to play 1/8: Your Job", "Every wave, YOU choose the monsters that attack the hero. Each monster attacks in its own way: read its card!\n\nHurt him enough that the Demon Lord believes you're trying, but never kill him. Every monster he defeats gives him XP, so your waves are also how he trains for the bosses.", "Next"],
	["How to play 2/8: Points", "Monsters cost points. Every wave has a minimum, shown at the top of the wave builder: you must spend at least that many points. There's no maximum, so send as many as you dare. The minimum grows every wave.\n\nPress + and - next to a monster to choose how many to send. Hover over a monster to read everything about it.", "Next"],
	["How to play 3/8: New Monsters", "You start with only Grunts. After every wave, the Demon Lord gives you something new: first new monsters, then modifiers that power up a whole wave (Strength, Speed and Poison).\n\nA card explains each one when you get it.", "Next"],
	["How to play 4/8: Spawn Speed", "The slider decides how fast your monsters come out.\n\nFAST (all at once): much more dangerous, so it hurts him more, but he only gets HALF the XP.\nSLOW (one at a time): easy for him, but he learns more and gets up to 1.5x the XP.\n\nHurt him enough for the Demon Lord, but train him enough for the bosses.", "Next"],
	["How to play 5/8: Suspicion", "The red bar at the top is the Demon Lord's suspicion. After each wave:\n- If the hero lost enough health, suspicion drops by 5. Wave 1 needs 35%, and every wave after needs 1% more.\n- If he lost less, it rises, by up to 40 if he was barely touched.\n\nAt 100 you're caught and the game is over. If the hero dies, it's over too.", "Next"],
	["How to play 6/8: Orders and Malfunctions", "From wave 2, the Demon Lord gives you an ORDER, like \"Send at least 3 x Bat\". Obey it and suspicion drops by 5. Ignore it and it rises by 15.\n\nSometimes the spawner MALFUNCTIONS: Reinforcements (extra random monsters), Jammed (everything comes out at once) or Budget cut (one monster can't be sent). Plan around them!", "Next"],
	["How to play 7/8: The Hero Grows", "Kills give him XP. Every level up gives him +10 health and +2 damage, then he rolls a dice for a bonus:\n1: +20 health    2: +4 damage    3: faster slash\n4: +15 speed    5: wider slash    6: JACKPOT, two bonuses!\n\nAt level 3 he learns a fireball, and at level 6 a spin attack. The Appraisal panel on the left tracks all of it. During a fight it hides: press SPACE (or Pause) to freeze the fight and read it. Press F to play at 2x speed.", "Next"],
	["How to play 8/8: Bosses", "Every 5th wave, the Demon Lord sends a boss himself. You can't choose anything in that fight, so make sure the hero has levelled up enough before it!\n\nBetween waves, he heals half his health.", "Let's go!"],
]

const ENDING := [
	["He Made It", "Fifteen waves, and the hero is still standing.\nStronger than ever, and heading straight for the castle.", "Next", HERO_HAPPY],
	["The Demon Lord", "The Demon Lord grumbles that you're going soft.\nYou tell him the hero just got lucky. Very lucky. Fifteen times.", "Next", DEMON_SMILE],
	["Someday...", "When the hero finally reaches the throne room,\nyou'll be there waiting. Purely for work reasons.\n\nThe End.", "Play again", HERO_BLUSH],
]
