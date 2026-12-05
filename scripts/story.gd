class_name Story
## The story: intro, NPC conversations (which change as you progress), Brushwick's
## shop, the two stones and the ending.
##
## Canvasia is losing its colours to the Gray Blight. Rook, an apprentice painter with
## the rare Painted Step (merging into walls), and Pip, a paint sprite, must recover
## the Sunstone (Hollow Keep) and the Moonstone (Tidewater Crypt) to repaint the world.


static func on_level_start(g: Game) -> void:
	if g.level_id == "field" and not Session.flag("intro"):
		await _intro(g)
	elif g.level_id == "field" and Session.flag("moonstone") and not Session.flag("ending"):
		await _ending(g)
	elif g.level_id == "field" and Session.flag("sunstone") and not Session.flag("sun_return"):
		Session.set_flag("sun_return")
		await _scene(g, [
			["pip", "Look, Rook! The colours are coming back... a little."],
			["pip", "And the gray crystals blocking the path past the river are gone! The Tidewater Crypt is that way, north-east."],
			["pip", "Brushwick might have something useful for the trip. Let's check his shop first!"],
		])
	elif g.level_id == "keep" and not Session.flag("keep_intro"):
		Session.set_flag("keep_intro")
		await _scene(g, [["pip", "The Hollow Keep... The Sunstone should be somewhere deep inside. Stay close to the walls, Rook!"]])
	elif g.level_id == "crypt" and not Session.flag("crypt_intro"):
		Session.set_flag("crypt_intro")
		await _scene(g, [
			["pip", "Brrr. The Tidewater Crypt. I can hear water... and something whispering."],
			["pip", "Careful: ghosts can float right into the walls. Being a painting won't hide you from them!"],
		])


static func _scene(g: Game, lines: Array) -> void:
	g.state = "cutscene"
	await g.get_tree().create_timer(0.6).timeout
	await g.dialogue.say(lines)
	g.state = "play"
	Session.save()


static func _intro(g: Game) -> void:
	g.state = "cutscene"
	g.hud.cinema(true)
	await g.get_tree().create_timer(1.0).timeout
	await g.dialogue.say([
		["", "Canvasia. A world painted by hand, where every colour is alive..."],
		["", "...until the GRAY BLIGHT came, and the colours began to fade."],
	])
	var pip := Pip.new()
	g.add_child(pip)
	pip.global_position = g.player.global_position + Vector3(4, 3, -2)
	g.pip = pip
	g.sfx.play("pickup", 0.0)
	await g.get_tree().create_timer(0.8).timeout
	await g.dialogue.say([
		["pip", "Rook! Rook, wake up! It's me, Pip!"],
		["pip", "The Blight is spreading. Brushwick Village is already half gray!"],
		["pip", "Grandmaster Brushwick says only the SUNSTONE and the MOONSTONE can repaint Canvasia."],
		["pip", "The Sunstone is in the Hollow Keep, straight north up the path. And you have the Painted Step!"],
		["pip", "Walk up to a wall and press B: you'll become a painting and slide right along it. Over pits, around corners, anywhere!"],
		["pip", "Talk to people with A. And cut the tall grass: you'll find paint drops to spend at Brushwick's shop."],
		["pip", "Let's go save the colours!"],
	])
	Session.set_flag("intro")
	Session.set_flag("pip")
	g.hud.cinema(false)
	g.state = "play"
	Session.save()


static func talk(g: Game, n: Npc) -> void:
	g.state = "talk"
	match n.npc_id:
		"brushwick":
			await _shop(g)
		"mira":
			await g.dialogue.say(_mira_lines())
			if Session.flag("sunstone") and not Session.flag("mira_gift"):
				Session.set_flag("mira_gift")
				await g.give("coins50", true)
		"tibbs":
			await g.dialogue.say(_tibbs_lines())
		"sable":
			await g.dialogue.say(_sable_lines(g))
		"hollis":
			await _hollis(g)
	g.state = "play"
	Session.save()


static func _mira_lines() -> Array:
	if Session.flag("moonstone"):
		return [["mira", "Look at this sky! The colours are back... and brighter than before."], ["mira", "Fine. You win this time, Rook. Next time I'm painting the sunset."]]
	if Session.flag("sunstone"):
		return [
			["mira", "You actually got the Sunstone? Hmph. Not bad... for an apprentice."],
			["mira", "The Tidewater Crypt is crawling with ghosts. They swim through stone like it's water."],
			["mira", "They say the Wraith down there can hide in the walls too. Shoot it when it comes out, then finish it with your sword."],
			["mira", "Here, take these paint drops. Don't make me rescue you."],
		]
	return [
		["mira", "Oh. It's you, Rook. The apprentice who walks into walls."],
		["mira", "I'm Mira, Brushwick's best student. I'll repaint Canvasia myself, so don't get in my way."],
		["mira", "...But if you insist on going to the Hollow Keep: chasms are no problem if you slide along the wall as a painting."],
		["mira", "And hold A after a swing to charge a spin attack. Everyone knows that."],
	]


static func _tibbs_lines() -> Array:
	if Session.flag("moonstone"):
		return [["tibbs", "You did it, Rook! When I grow up I'm gonna merge into walls too!"]]
	if Session.has_item("bombs"):
		return [["tibbs", "Ink bombs! I saw a cracked rock pile north of the bridge. And Grandma Sable says there's a cracked wall in the crypt too!"]]
	return [
		["tibbs", "Hi Rook! Did you know cutting grass gives you paint drops? I've got, like, three."],
		["tibbs", "Brushwick sells INK BOMBS. They blow up cracked walls. Boom!"],
	]


static func _sable_lines(g: Game) -> Array:
	var night := g.is_night()
	var lines := []
	if night:
		lines.append(["sable", "Out at night, dearie? The lamps keep the village bright, but the fields get dark."])
	else:
		lines.append(["sable", "What a lovely day. Well, as lovely as gray can be."])
	if int(Session.data["heart_pieces"]) < 4:
		lines.append(["sable", "Four PIECES OF HEART make a whole heart, you know. One sits on that little island in the river."])
		lines.append(["sable", "You'd need something to pull yourself across... a grapple of some sort."])
	lines.append(["sable", "And there's a ledge in the south-east, past a chasm. Only a painting could reach it, I'd say."])
	lines.append(["sable", "The Paint Spring in the pines up north-east will patch you right up. And the island on Mirror Lake hides something too."])
	return lines


# ------------------------------------------------------------------ farm quest
static func _caught() -> int:
	return int(Session.data.get("chickens", 0))


static func _hollis(g: Game) -> void:
	if Session.flag("chicken_done"):
		await g.dialogue.say([["hollis", "The girls are all home safe, thanks to you. Visit the cows any time: they're generous with their milk!"]])
		return
	if not Session.flag("chicken_quest"):
		Session.set_flag("chicken_quest")
		await g.dialogue.say([
			["hollis", "Oh, thank goodness, a traveller! I'm Hollis. This is my farm."],
			["hollis", "Five of my chickens got spooked by the Blight and ran off! They're wearing little red bandanas."],
			["hollis", "They're quick, mind. Corner one and press A to catch it. I'll make it worth your while!"],
		])
		return
	if _caught() < 5:
		await g.dialogue.say([["hollis", "You've found %d of my 5 chickens. Try the fields, the forest... even near the lake!" % _caught()]])
		return
	Session.set_flag("chicken_done")
	await g.dialogue.say([["hollis", "All five! You're a natural chicken wrangler. Here, I found this in the hayloft. It's yours!"]])
	await g.give("heart_piece", true)


static func catch_chicken(g: Game, a: Animal) -> void:
	if not Session.flag("chicken_quest"):
		g.hud.toast("A chicken in a red bandana? It must belong to someone...", 2.0)
		g.sfx.play("cluck", 0.2, -4.0)
		return
	Session.data["chickens"] = _caught() + 1
	if a.has_meta("cell"):
		Session.mark(g.level_id, a.get_meta("cell"))
	g.sfx.play("cluck", 0.0, -2.0)
	g.sfx.play("key", 0.0, -6.0)
	Fx.burst(g, a.global_position + Vector3(0, 0.5, 0), Color(1, 1, 1), 14, 3.0, 0.1)
	a.queue_free()
	g.hud.toast("Caught a runaway chicken! (%d/5)%s" % [_caught(), "  Back to Hollis!" if _caught() >= 5 else ""], 2.5)
	Session.save()


# ------------------------------------------------------------------ shop
static func _shop(g: Game) -> void:
	await g.dialogue.say([["brushwick", "Ho ho! Welcome to Brushwick's Paint & Sundries, young Rook."]])
	while true:
		var opts := []
		var ids := []
		if not Session.has_item("bombs"):
			opts.append("Ink Bomb bag + 5 bombs  (30)")
			ids.append(["bombs", 30])
		else:
			opts.append("5 Ink Bombs  (15)")
			ids.append(["bomb5", 15])
		if Session.has_item("bow"):
			opts.append("10 Paint Arrows  (10)")
			ids.append(["arrow10", 10])
		if not Session.flag("bought_flask"):
			opts.append("Paint Flask: bigger paint meter  (60)")
			ids.append(["flask", 60])
		if not Session.flag("bought_heart"):
			opts.append("Piece of Heart  (80)")
			ids.append(["heart", 80])
		opts.append("Just looking, thanks")
		ids.append(["leave", 0])
		var i := await g.dialogue.choose("brushwick", "You have %d paint drops. What'll it be?" % int(Session.data["coins"]), opts)
		var pick: Array = ids[i]
		if pick[0] == "leave":
			await g.dialogue.say([["brushwick", "Come back any time! And mind the Blight."]])
			return
		if int(Session.data["coins"]) < int(pick[1]):
			g.sfx.play("deny")
			await g.dialogue.say([["brushwick", "Hmm, not enough paint drops for that one. Try cutting some grass!"]])
			continue
		Session.data["coins"] = int(Session.data["coins"]) - int(pick[1])
		g.sfx.play("coin", 0.0)
		match pick[0]:
			"bombs":
				await g.give("bombs", true)
			"bomb5":
				Session.data["bombs"] = min(20, int(Session.data["bombs"]) + 5)
				await g.dialogue.say([["brushwick", "Five fresh ink bombs. Handle with care!"]])
			"arrow10":
				Session.data["arrows"] = min(50, int(Session.data["arrows"]) + 10)
				await g.dialogue.say([["brushwick", "Ten paint arrows, fletched with my own brushes."]])
			"flask":
				Session.set_flag("bought_flask")
				Session.data["paint_max"] = 150.0
				g.player.paint_max = 150.0
				g.player.energy = 150.0
				await g.dialogue.say([["", "You got the PAINT FLASK! Your paint meter is half again as big."]])
			"heart":
				Session.set_flag("bought_heart")
				await g.give("heart_piece", true)
		Session.save()


# ------------------------------------------------------------------ stones & ending
static func got_stone(g: Game, kind: String) -> void:
	g.state = "cutscene"
	g.player.hold_up(kind)
	g.sfx.play("fanfare", 0.0, -2.0)
	g.music.stop()
	if kind == "sunstone":
		await g.dialogue.say([
			["", "You got the SUNSTONE!\nWarm golden light pours out of it."],
			["pip", "We did it! I can feel the colours waking up already!"],
			["pip", "One stone down. Let's get back to the village!"],
		])
		Session.set_flag("sunstone")
		g.player.hold_up("")
		g.go_to("field", Vector2i(10, 3), "The Gray Blight recedes...")
	else:
		await g.dialogue.say([
			["", "You got the MOONSTONE!\nIt glows with a cool silver light."],
			["pip", "Both stones! Rook, let's take them to Brushwick, right now!"],
		])
		Session.set_flag("moonstone")
		g.player.hold_up("")
		g.go_to("field", Vector2i(9, 26), "")


static func _ending(g: Game) -> void:
	g.state = "cutscene"
	g.hud.cinema(true)
	await g.get_tree().create_timer(1.0).timeout
	await g.dialogue.say([
		["brushwick", "The Sunstone and the Moonstone... together at last. Stand back, everyone!"],
		["", "Brushwick raises both stones. Light and colour pour across Canvasia like spilled paint."],
		["mira", "...Whoa."],
		["tibbs", "The sky is BLUE! And the grass is SO green!"],
		["sable", "I'd forgotten what my garden looked like. Thank you, dearie."],
		["mira", "Okay, okay. You're not a bad painter, Rook. For an apprentice."],
		["pip", "We did it, Rook. We repainted the whole world!"],
	])
	Session.set_flag("ending")
	Session.save()
	g.env.adjustment_saturation = 1.15
	g.music.play_track("ending")
	await g.menu.show_credits()
	g.hud.cinema(false)
	g.music.play_track("field")
	g.state = "play"
	g.hud.toast("Canvasia is saved! Keep exploring: there may be secrets left.", 4.0)
