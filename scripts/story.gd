class_name Story
## The story: intro, NPC conversations (which change as you progress), Brushwick's
## shop, the two stones and the ending.
##
## Canvasia is losing its colours to the Gray Blight. Rook, an apprentice painter with
## the rare Painted Step (merging into walls), and Pip, a paint sprite, must recover
## the Sunstone (Hollow Keep) and the Moonstone (Tidewater Crypt) to repaint the world.
## Behind the Blight is Vaun the Unpainter, Brushwick's lost apprentice. He kidnaps
## Mira, steals both stones and raises the Gray Spire, where the final battle waits.


static func on_level_start(g: Game) -> void:
	if await Story2.on_level_start(g):
		return
	if g.level_id == "field" and not Session.flag("intro"):
		await _intro(g)
	elif g.level_id == "field" and Session.flag("vaun_beaten") and not Session.flag("ending"):
		await _ending(g)
	elif g.level_id == "field" and Session.flag("moonstone") and not Session.flag("stolen"):
		await _stolen(g)
	elif g.level_id == "peaks" and not Session.flag("peaks_intro"):
		Session.set_flag("peaks_intro")
		await _scene(g, [
			["pip", "Brrr! Frostpeak! Rook, everything's so... white. Even the colours up here are frozen."],
			["pip", "Brushwick says the Frostpeak Temple at the summit holds a Prism Shard. With that, your sword could cut through anything!"],
		])
	elif g.level_id == "temple" and not Session.flag("temple_intro"):
		Session.set_flag("temple_intro")
		await _scene(g, [["pip", "The Frostpeak Temple. Careful, the floors are slippery! Blocks on ice will slide until they hit something."]])
	elif g.level_id == "spire" and not Session.flag("spire_intro"):
		Session.set_flag("spire_intro")
		await _scene(g, [
			["pip", "So this is Vaun's tower... Everything in here is gray. Even the air."],
			["pip", "Vaun's up at the very top with both stones. Let's climb!"],
		])
	elif g.level_id == "spire_top" and not Session.flag("vaun_talk"):
		Session.set_flag("vaun_talk")
		await _scene(g, [
			["vaun", "So the little wall-walker climbed my tower."],
			["vaun", "I was Brushwick's apprentice once. I painted until my hands bled, and still the colours faded. They always fade."],
			["vaun", "A gray world never disappoints anyone. Let me show you how peaceful it is... inside a painting."],
			["pip", "Rook, he's hiding in those canvases! Find the real one: watch for his eyes!"],
		])
	elif g.level_id == "field" and Session.flag("sunstone") and not Session.flag("sun_return"):
		Session.set_flag("sun_return")
		await _scene(g, [
			["pip", "Look, Rook! The colours are coming back... a little."],
			["tibbs", "Rook! ROOK! Mira's gone! A man in a gray mask came looking for her, and then she ran off toward the crypt!"],
			["sable", "He didn't look like anyone from around here, dearie. All gray, like the Blight itself."],
			["pip", "The gray crystals past the river are gone too. The Tidewater Crypt is north-east. Let's hurry!"],
			["pip", "Brushwick sells Ink Bombs. They might come in handy down there."],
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


## Moonstone recovered: Vaun crashes the celebration and steals both stones.
static func _stolen(g: Game) -> void:
	g.state = "cutscene"
	g.hud.cinema(true)
	await g.get_tree().create_timer(1.0).timeout
	await g.dialogue.say([
		["brushwick", "The Moonstone! And Mira, safe and sound. Rook, you've done it. Now, together the stones will..."],
	])
	var vaun := Npc.new()
	vaun.npc_id = "vaun"
	g.add_child(vaun)
	vaun.global_position = g.cell_center(Vector2i(10, 24))
	Fx.burst(g, vaun.global_position + Vector3(0, 1.0, 0), Color(0.6, 0.6, 0.65), 30, 5.0, 0.2)
	g.sfx.play("ghost", 0.0, 0.0)
	g.add_shake(0.3)
	await g.dialogue.say([
		["vaun", "...will make a lovely addition to my collection."],
		["brushwick", "Vaun?! After all these years..."],
		["vaun", "Hello, old master. You taught me that colour is life. You never told me how quickly life fades."],
		["mira", "You! You're the one who sent that Wraith after me!"],
		["vaun", "And the apprentice who walks into walls. Charming. Keep your Painted Step, Rook. I'll take the stones."],
	])
	g.sfx.play("boom", 0.0)
	g.add_shake(0.5)
	g.env.adjustment_saturation = 0.55
	Fx.burst(g, vaun.global_position + Vector3(0, 1.0, 0), Color(0.6, 0.6, 0.65), 40, 6.0, 0.25)
	vaun.queue_free()
	await g.get_tree().create_timer(0.8).timeout
	await g.dialogue.say([
		["", "Vaun vanishes with both stones. Far to the east, a gray tower tears its way out of the hill."],
		["brushwick", "The Gray Spire... He'll drain every colour in Canvasia from up there."],
		["mira", "Then we climb it. Well, YOU climb it, Rook. I'll keep the village safe."],
		["pip", "The Spire is on the hill east of the river. Let's go get those stones back!"],
	])
	Session.set_flag("stolen")
	g.hud.cinema(false)
	g.state = "play"
	Session.save()
	g.go_to("field", Vector2i(9, 26), "The Gray Spire has risen in the east...")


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
		["", "Long ago, a gifted apprentice named Vaun left Brushwick Village and never returned."],
		["", "Then the GRAY BLIGHT came, and the colours began to fade."],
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
		"lyle":
			await _lyle(g)
		"moss":
			await Story2.moss(g)
		"omar":
			await g.dialogue.say(_omar_lines())
		"kestrel":
			await g.dialogue.say([["kestrel", "Rookery's got a bakery again. Tam eats there every day. ...Thanks, Rook."]])
		"curator":
			await g.dialogue.say([["curator", "..."]])
		"yuki":
			await g.dialogue.say([["yuki", "You came up the mountain pass? Cool! Watch out for the yetis, they throw snowballs. Hold RT to block them!"], ["yuki", "Fjell says only fire can melt temple ice. I bet it's somewhere inside."]])
		"fjell":
			await g.dialogue.say([["fjell", "Hmph. A painter, this far up? The temple is at the summit, up the stairs past the frozen lake."], ["fjell", "Inside guards a knight of ice. His blade swings wide and slow. A good shield, raised at the very last moment, will stagger him."], ["fjell", "And the Rimewyrm... it breathes in before it breathes out. Give it a mouthful of fire."]])
		"juniper":
			await _juniper(g)
		"reel":
			await _reel(g)
		"kiki":
			await _kiki(g)
		"dash":
			await g.dialogue.say(_dash_lines())
			if Session.flag("mira_rescued") and not Session.flag("dash_letter"):
				Session.set_flag("dash_letter")
				await g.dialogue.say([["dash", "Oh! Special delivery from Mira. She said 'for the apprentice, don't read it'. ...I didn't read it."], ["", "Inside the envelope: 30 paint drops and a note. 'Thanks. Don't let it go to your head. -M'"]])
				g.add_coins(30)
		"mira_captive":
			await g.dialogue.say([["mira", "Rook?! Don't just stand there gawking. That Wraith is right behind you!"]])
		_:
			if n.npc_id.begins_with("folk"):
				await g.dialogue.say([[n.npc_id, _folk_line(n.npc_id)]])
	g.state = "play"
	Session.save()


static func _omar_lines() -> Array:
	if Session.flag("beat_forge"):
		return [["omar", "You beat the forge golem?! I'm putting that on a souvenir mug. 'I Survived Anvilos.' Twenty paint drops. Okay, for you, nineteen."]]
	if Session.flag("ochre"):
		return [["omar", "The Cinder Forge is past the lava river. The crystal on the far bank opens its gate. Just throw something at it! I usually throw my lunch."]]
	return [
		["omar", "Welcome, welcome, to the Ashen Dunes! I am Omar, the finest desert guide in Canvasia. Also the only one."],
		["omar", "Tip number one: sand gets EVERYWHERE. Tip number two: scorpions block swords with their claws. Hit them from the side or flip them."],
		["omar", "Tip number three: the Sandscar Ruins are west. Tip number four costs extra."],
	]


static func _mira_lines() -> Array:
	if Session.flag("finale"):
		return [["mira", "Brushwick says I'm 'almost' as good as you now. ALMOST. I'm going to frame that word and throw it in the lake."]]
	if Session.flag("dash_confessed") and not Session.flag("curator_beaten"):
		return [["mira", "Dash is delivering my mail for free. He's also sweeping my porch. And he cried a bit. We're... okay."], ["mira", "Go. Get Brushwick back. I'll guard his frame."]]
	if Session.flag("vaun_join") and not Session.flag("curator_beaten"):
		return [["mira", "I'm guarding Brushwick's frame. Someone keeps trying to hang a hat on it. It's Tibbs."], ["mira", "Watch Vaun for me, okay? ...And watch your back."]]
	if Session.flag("vaun_beaten"):
		return [["mira", "You beat Vaun AND got him to pick up a brush again? Fine. You're officially a painter, Rook."], ["mira", "...Rival painter. Don't forget the rival part."]]
	if Session.flag("stolen"):
		return [["mira", "I'm watching the village. You go knock that tower down."], ["mira", "Vaun hides in his paintings. Shoot the one with his eyes, then hit him while he's dazed."], ["mira", "When he gets huge, get behind him. Or grapple straight to that gem on his back."]]
	if Session.flag("mira_rescued"):
		return [["mira", "I owe you one. Don't get used to it."]]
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
	if Session.flag("brushwick_framed"):
		return [["tibbs", "Mr. Brushwick is a PAINTING now! I asked if I could hang my hat on him. He said no. Then he said yes. Then no again."]]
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


static func _dash_lines() -> Array:
	if Session.flag("finale"):
		return [["dash", "Dash, Canvasia Post! Now delivering ONLY good news. And Mira's mail. Forever, apparently."]]
	if Session.flag("dash_confessed"):
		return [["dash", "I'm running laps around the village to clear my head. Lap two hundred and six. I feel a LITTLE better."]]
	if Session.flag("stolen") and not Session.flag("vaun_beaten"):
		return [["dash", "Mail's late today. Hard to find houses when they're all the same shade of gray!"]]
	return [["dash", "Dash, Canvasia Post! Fastest legs in the village. Well, second fastest since you showed up."]]


static func _folk_line(id: String) -> String:
	var lines := [
		"Have you tried rolling into the trees? Sometimes things fall out!",
		"Hold LT to lock on to a monster. Makes the sword so much easier to aim.",
		"My grandpa says the hint statues around Canvasia know everything. Talk to them!",
		"Throw a pot at a monster! Bonk! Very satisfying.",
		"I saw a gray wolf in the pines. Dodge when it lunges!",
		"Old Reel's been fishing off that pier since before I was born.",
		"Juniper the witch lives by the Paint Spring. Her potions taste like rainbows.",
		"There's a cat merchant at Hollis Farm! She sells the fanciest gear.",
	]
	if Session.flag("stolen") and not Session.flag("vaun_beaten"):
		return "The sky's gone all gray again... Please, get those stones back!"
	return lines[(hash(id) + int(Session.data["play_time"] / 30.0)) % lines.size()]


## Hint statues: tell you what to do next.
static func hint(g: Game) -> void:
	g.state = "talk"
	g.sfx.play("secret", 0.0, -8.0)
	var t := ""
	if not Session.flag("sunstone"):
		t = "The SUNSTONE rests in the Hollow Keep, at the top of the north stairs. Slide along walls to cross chasms."
	elif not Session.has_item("bombs"):
		t = "Brushwick sells INK BOMBS. Cracked walls hide secrets: one near the bridge, one in the crypt."
	elif not Session.flag("moonstone"):
		t = "Mira is held in the Tidewater Crypt, north-east past the river. The GRAPPLE BRUSH waits in its west gallery."
	elif not Session.flag("vaun_beaten"):
		t = "The Gray Spire stands on the eastern hill. Push the blocks onto both switches, clear the arena, and merge along the tower wall for the Boss Key."
	elif not Session.flag("act2"):
		t = "Visit the village after the celebration. Something stirs..."
	elif not Session.flag("ochre"):
		t = "The Ashen Dunes lie past the old sandstorm, south of Mirror Lake. The OCHRE PIGMENT sleeps in the Sandscar Ruins to the west. Flip Scarabrass with a ring when it rears up."
	elif not Session.flag("crimson"):
		t = "The CINDER FORGE smoulders east of the dunes, across a lava river. Hit the crystal on the far bank with the Paint Ring. Hammer the golem's white-hot foot."
	elif not Session.flag("curator_beaten"):
		t = "The SUNKEN GALLERY lies under the Mirror Lake bridge. Knock back the Curator's bolts, hammer his Hand, and parry when the floor falls away."
	elif not Session.flag("prism_blade"):
		t = "A mountain pass at the north-east corner of the pines leads to FROSTPEAK. Its temple hides the Prism Shard. Fire is the key to its ice."
	else:
		t = "Heart pieces: %d of 15. Bounties: see Marshal Moss. Lost Hues: %d of 30. Lyle's range, the frozen lake and Brushwick's rewards still hold prizes." % [int(Session.data["heart_pieces"]), int(Session.data.get("hues", 0))]
	await g.dialogue.say([["", "The statue's eyes glow...\n" + t]])
	g.state = "play"


# ------------------------------------------------------------------ witch, fisherman, merchant
static func _juniper(g: Game) -> void:
	await g.dialogue.say([["juniper", "Mm? A visitor at my spring. I'm Juniper. I brew potions from Paint Spring water."]])
	while true:
		var opts := ["Red Potion: restores all hearts  (30)", "Blue Potion: refills paint and heals 2 hearts  (20)", "No thanks"]
		var i := await g.dialogue.choose("juniper", "Potions need a BOTTLE. Your first one comes free with a purchase. You have %d drops." % int(Session.data["coins"]), opts)
		if i == 2:
			await g.dialogue.say([["juniper", "Come back when you're hurt. You always come back when you're hurt."]])
			return
		var price := 30 if i == 0 else 20
		if int(Session.data["coins"]) < price:
			g.sfx.play("deny")
			await g.dialogue.say([["juniper", "No drops, no potion. The spring gives freely; I don't."]])
			continue
		if Session.has_item("bottle") and Session.data.get("bottle", "empty") != "empty":
			await g.dialogue.say([["juniper", "Your bottle's still full, silly. Drink it first."]])
			continue
		Session.data["coins"] = int(Session.data["coins"]) - price
		var first := not Session.has_item("bottle")
		Session.give_item("bottle")
		Session.data["bottle"] = "red" if i == 0 else "blue"
		g.sfx.play("coin", 0.0)
		if first:
			await g.dialogue.say([["", "You got a BOTTLE with a %s POTION!\nEquip it with Y and drink it with X when you need it." % ("RED" if i == 0 else "BLUE")]])
		else:
			await g.dialogue.say([["juniper", "There. Don't drink it all at once. ...Actually, do. That's how potions work."]])
		Session.save()


static func _reel(g: Game) -> void:
	var rec := int(Session.data.get("fish_record", 0))
	var i := await g.dialogue.choose("reel", "Ahoy, lad. Want to try your luck off my pier? 10 drops for the rod. Biggest catch so far: %d cm." % rec, ["Fish! (10)", "Maybe later"])
	if i != 0:
		await g.dialogue.say([["reel", "The fish'll wait. They're patient. Not like me."]])
		return
	if int(Session.data["coins"]) < 10:
		await g.dialogue.say([["reel", "No drops? Cut some grass, come back."]])
		return
	Session.data["coins"] = int(Session.data["coins"]) - 10
	await g.dialogue.say([["reel", "Cast from the end of the pier. When the bobber dips and you see the '!', press A. Quick, now!"]])
	g.state = "play"
	Fishing.start(g)


static func fish_result(g: Game, cm: int) -> void:
	g.state = "talk"
	var rec := int(Session.data.get("fish_record", 0))
	var lines := []
	if cm <= 0:
		lines.append(["reel", "It got away! Happens to the best of us."])
	else:
		lines.append(["", "You caught a %d cm %s!" % [cm, ["sunfish", "paint trout", "blue gill", "lake bass", "rainbow carp"][cm % 5]]])
		var reward := cm / 4
		g.add_coins(reward)
		lines.append(["reel", "Ha! I'll trade you %d drops for it." % reward])
		if cm > rec:
			Session.data["fish_record"] = cm
			lines.append(["reel", "That's a new record!"])
			if cm >= 60 and not Session.flag("angler"):
				Session.set_flag("angler")
				g.add_coins(100)
				lines.append(["reel", "Sixty centimetres! I haven't seen one that big in years. Here, take my savings: 100 drops!"])
	await g.dialogue.say(lines)
	g.state = "play"
	Session.save()


static func _kiki(g: Game) -> void:
	await g.dialogue.say([["kiki", "Nya-hello! Kiki's Traveling Wares, finest goods from beyond the mountains!"]])
	while true:
		var opts := []
		var ids := []
		if not Session.flag("quiver"):
			opts.append("Big Quiver: carry 99 arrows  (80)")
			ids.append(["quiver", 80])
		if not Session.flag("bombbag"):
			opts.append("Big Bomb Bag: carry 40 bombs  (80)")
			ids.append(["bombbag", 80])
		if not Session.flag("charm"):
			opts.append("Hero's Charm: halves big hits  (150)")
			ids.append(["charm", 150])
		opts.append("Just browsing")
		ids.append(["leave", 0])
		var i := await g.dialogue.choose("kiki", "You have %d drops. See anything shiny?" % int(Session.data["coins"]), opts)
		var pick: Array = ids[i]
		if pick[0] == "leave":
			await g.dialogue.say([["kiki", "Come back soon! Kiki's always somewhere."]])
			return
		if int(Session.data["coins"]) < int(pick[1]):
			g.sfx.play("deny")
			await g.dialogue.say([["kiki", "Nya... not enough drops, friend."]])
			continue
		Session.data["coins"] = int(Session.data["coins"]) - int(pick[1])
		Session.set_flag(pick[0])
		g.sfx.play("fanfare", 0.0, -6.0)
		var names := {"quiver": "the BIG QUIVER! You can carry 99 arrows.", "bombbag": "the BIG BOMB BAG! You can carry 40 bombs.", "charm": "the HERO'S CHARM! Hits that deal a whole heart or more are halved."}
		await g.dialogue.say([["", "You got " + names[pick[0]]]])
		Session.save()


static func _lyle(g: Game) -> void:
	if not Session.has_item("bow"):
		await g.dialogue.say([["lyle", "An archery range needs an archer, friend. Come back when you've got a bow."]])
		return
	var best := int(Session.data.get("archery_best", 0))
	var i := await g.dialogue.choose("lyle", "Lyle's Hilltop Range! 30 seconds, arrows on me. 15 points wins a prize, 25 wins my best. Record: %d. 10 drops?" % best, ["Let's shoot! (10)", "Not now"])
	if i != 0:
		await g.dialogue.say([["lyle", "The targets will wait."]])
		return
	if int(Session.data["coins"]) < 10:
		await g.dialogue.say([["lyle", "Ten drops, friend. Range upkeep."]])
		return
	Session.data["coins"] = int(Session.data["coins"]) - 10
	await g.dialogue.say([["lyle", "Stand on the hill and face south. Targets pop up below. Ready... GO!"]])
	g.state = "play"
	Archery.start(g)


static func archery_result(g: Game, score: int) -> void:
	g.state = "talk"
	var lines := [["lyle", "Time! You scored %d." % score]]
	var best := int(Session.data.get("archery_best", 0))
	if score > best:
		Session.data["archery_best"] = score
		lines.append(["lyle", "That's a new record!"])
	await g.dialogue.say(lines)
	if score >= 25 and not Session.flag("archery_gold"):
		Session.set_flag("archery_gold")
		await g.dialogue.say([["lyle", "Twenty-five?! Incredible. Take this, I won it at a fair years ago."]])
		await g.give("heart_piece", true)
	elif score >= 15 and not Session.has_item("ice_arrows"):
		await g.dialogue.say([["lyle", "Fine shooting! These are yours: ice arrows from the far north. Try freezing the lake."]])
		await g.give("ice_arrows", true)
	else:
		g.add_coins(score * 2)
		await g.dialogue.say([["lyle", "Here's %d drops for the effort." % (score * 2)]])
	g.state = "play"
	Session.save()


static func gelid_defeated(g: Game, at: Vector3) -> void:
	g.state = "cutscene"
	await g.get_tree().create_timer(0.8).timeout
	await g.dialogue.say([["", "Gelid's ice armour shatters. Inside the frozen shield, something glows..."]])
	await g.give("fire_arrows", true)
	Session.set_flag("gelid")
	g.state = "play"
	Session.save()


static func got_prism(g: Game) -> void:
	g.state = "cutscene"
	g.player.hold_up("hue")
	g.sfx.play("fanfare", 0.0, -2.0)
	await g.dialogue.say([
		["", "You got the PRISM SHARD!\nIt splits light into every colour there is."],
		["pip", "Hold your sword up to it, Rook!"],
		["", "The shard melts into Rook's blade. You got the PRISM BLADE! Your sword now hits twice as hard."],
	])
	Session.set_flag("prism_blade")
	g.player.hold_up("")
	for mi in g.player.sword.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = Models.mat(Color(0.85, 0.6, 1.0), 2.0)
	g.state = "play"
	Session.save()


# ------------------------------------------------------------------ farm quest
static func _caught() -> int:
	return int(Session.data.get("chickens", 0))


static func _hollis(g: Game) -> void:
	if Session.flag("chicken_done") and not Session.flag("horse"):
		# saves from before 0.5 finished the quest without getting Dapple
		await g.dialogue.say([["hollis", "Oh! I almost forgot. My mare Dapple's been itching for adventure. Take her! Whistle and she'll come running."]])
		Session.set_flag("horse")
		await g.give("whistle", true)
		Session.save()
		return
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
	await g.dialogue.say([["hollis", "And one more thing. My mare Dapple's been itching for adventure. Take her! Whistle and she'll come running."]])
	Session.set_flag("horse")
	await g.give("whistle", true)
	Session.save()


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
	if Session.flag("brushwick_framed"):
		await g.dialogue.say([["brushwick", "Ho ho! Even trapped in a painting, a shopkeeper keeps his shop open! Just... take the items yourself. My arms are rather flat."]])
	else:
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
		var hues := int(Session.data.get("hues", 0))
		var claimed := int(Session.data.get("hue_rewards", 0))
		if hues >= (claimed + 1) * 10 and claimed < 3:
			opts.append("Show my Lost Hues (%d)" % hues)
			ids.append(["hues", 0])
		opts.append("Just looking, thanks")
		ids.append(["leave", 0])
		var i := await g.dialogue.choose("brushwick", "You have %d paint drops. What'll it be?" % int(Session.data["coins"]), opts)
		var pick: Array = ids[i]
		if pick[0] == "leave":
			await g.dialogue.say([["brushwick", "Come back any time! And mind the Blight."]])
			return
		if pick[0] == "hues":
			var claimed2 := int(Session.data.get("hue_rewards", 0)) + 1
			Session.data["hue_rewards"] = claimed2
			match claimed2:
				1:
					await g.dialogue.say([["brushwick", "Ten Lost Hues! The colours that fled the Blight are coming home. Here, for your trouble."]])
					await g.give("coins50", true)
					await g.give("coins50", true)
				2:
					await g.dialogue.say([["brushwick", "Twenty! My old palette is almost whole again. Take this, it was hidden in my paint cupboard."]])
					await g.give("heart_piece", true)
				3:
					Session.set_flag("prism_outfit")
					await g.dialogue.say([["brushwick", "All thirty! Ho ho! Let me repaint that tunic of yours with every colour you rescued."], ["", "Rook's outfit shimmers with gold and violet! (Visible next time you change area.)"]])
			Session.save()
			continue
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
				Session.data["bombs"] = min(Session.bomb_cap(), int(Session.data["bombs"]) + 5)
				await g.dialogue.say([["brushwick", "Five fresh ink bombs. Handle with care!"]])
			"arrow10":
				Session.data["arrows"] = min(Session.arrow_cap(), int(Session.data["arrows"]) + 10)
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
			["pip", "Both stones! And Mira's safe. Let's take them to Brushwick, right now!"],
		])
		Session.set_flag("moonstone")
		g.player.hold_up("")
		g.go_to("field", Vector2i(9, 26), "")


## The Wraith falls: Mira is freed and tells Rook about Vaun.
static func rescue_mira(g: Game) -> void:
	if Session.flag("mira_rescued"):
		return
	g.state = "cutscene"
	await g.get_tree().create_timer(1.0).timeout
	for n in g.npcs:
		if n.npc_id == "mira_captive":
			n.release()
	await g.dialogue.say([
		["mira", "...Took you long enough."],
		["mira", "A man in a gray mask, Vaun, sent that Wraith. He wanted me to lead him to the Moonstone. As if."],
		["mira", "He talked about Brushwick like he knew him. Like he hated him. Or missed him. Hard to tell with a mask on."],
		["mira", "Grab the stone. I'll meet you back in the village... and thanks, Rook."],
	])
	Session.set_flag("mira_rescued")
	for n in g.npcs:
		if n.npc_id == "mira_captive":
			Fx.burst(g, n.global_position + Vector3(0, 1.0, 0), Color(0.9, 0.5, 0.8), 20, 4.0)
			n.queue_free()
	g.npcs = g.npcs.filter(func(x): return is_instance_valid(x) and x.npc_id != "mira_captive")
	g.state = "play"
	Session.save()


## Vaun defeated at the top of the Spire.
static func vaun_defeated(g: Game) -> void:
	g.state = "cutscene"
	g.music.stop()
	await g.get_tree().create_timer(1.5).timeout
	var vaun := Npc.new()
	vaun.npc_id = "vaun"
	g.add_child(vaun)
	vaun.global_position = g.cell_center(Vector2i(10, 7))
	await g.dialogue.say([
		["vaun", "...Why does it still hurt? I took all the colour away. Nothing should hurt any more."],
		["pip", "Because colours fade, but people repaint them. That's what Brushwick meant!"],
		["vaun", "Repaint them... I'd forgotten that part."],
		["", "Vaun lets the stones go. Gold and silver light floods the Spire, and the gray cracks away like old paint."],
		["vaun", "Take them home, Rook. And tell the old man... I'd like to be an apprentice again, if he'll have me."],
	])
	Session.set_flag("vaun_beaten")
	Session.set_flag("sunstone")
	Session.set_flag("moonstone")
	Session.save()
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
		["vaun", "Master... I brought back what I took. And I'd like to start over."],
		["brushwick", "Ho ho. Every painter starts over, my boy. Pick up a brush. There's a whole world to repaint."],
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
