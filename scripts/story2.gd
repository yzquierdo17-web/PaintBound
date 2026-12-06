class_name Story2
## Act II: "The Unfinished".
##
## Right after Canvasia is repainted, the CURATOR steps out of thin air. He was the
## voice that whispered to Vaun all along. He wants Canvasia finished: framed and still
## forever, so nothing can ever fade (or change) again. He traps Brushwick in a painting
## and greets Pip as his runaway creation.
##
## Rook needs the two Primal Pigments (Ochre in the Sandscar Ruins, Crimson in the
## Cinder Forge) to break into the Curator's Sunken Gallery under Mirror Lake.
## Along the way: Mira, then a redeemed Vaun, fight beside you; Kestrel, a masked
## bounty-painter, duels you three times before joining you; and Dash the mailman
## confesses he's been the Curator's courier all along.


static func ally(g: Game, id: String) -> void:
	Session.data["ally"] = id
	if g.ally and is_instance_valid(g.ally):
		Fx.burst(g, g.ally.global_position + Vector3(0, 1, 0), Color(1, 1, 1), 12, 3.0, 0.1)
		g.ally.queue_free()
		g.ally = null
	if id != "":
		g._spawn_ally()


static func _npc(g: Game, id: String, c: Vector2i) -> Npc:
	var n := Npc.new()
	n.npc_id = id
	g.add_child(n)
	n.global_position = g.cell_center(c)
	return n


static func _poof(g: Game, n: Node3D, col := Color(0.95, 0.9, 0.75)) -> void:
	if is_instance_valid(n):
		Fx.burst(g, n.global_position + Vector3(0, 1.0, 0), col, 24, 5.0, 0.16)
		n.queue_free()


## Level-entry scenes for Act II. Returns true if one played.
static func on_level_start(g: Game) -> bool:
	if g.level_id == "field" and Session.flag("ending") and not Session.flag("act2"):
		await twist(g)
		return true
	if g.level_id == "field" and Session.flag("curator_beaten") and not Session.flag("finale"):
		await finale(g)
		return true
	if g.level_id == "field" and Session.flag("crimson") and not Session.flag("dash_confessed"):
		await dash_confession(g)
		return true
	if g.level_id == "dunes" and not Session.flag("dunes_intro"):
		Session.set_flag("dunes_intro")
		await Story._scene(g, [
			["pip", "The ASHEN DUNES... Brushwick used to say the desert was painted with only three colours. Hot, hotter and ouch."],
			["mira", "The Sandscar Ruins are west. The Ochre Pigment should be inside. And that smoking mountain to the east is the Cinder Forge."],
			["mira", "Scorpions block a sword with their pincers. Hit them from the side. Or let me shoot them. Mostly let me shoot them."],
		])
		return true
	if g.level_id == "dunes" and Session.flag("ochre") and not Session.flag("vaun_join"):
		await vaun_joins(g)
		return true
	if g.level_id == "ruins" and not Session.flag("ruins_intro"):
		Session.set_flag("ruins_intro")
		await Story._scene(g, [
			["mira", "Ugh, sand in my brushes already. Okay, Rook: these ruins are old. Really old. The floors here crack if you stand still."],
			["pip", "Cracked tiles crumble! Keep moving and you'll be fine. Probably."],
		])
		return true
	if g.level_id == "forge" and not Session.flag("forge_intro"):
		Session.set_flag("forge_intro")
		await Story._scene(g, [
			["vaun", "The Cinder Forge. The Curator had me build his frames here, once. Gilded edges, hammered from living paint."],
			["vaun", "Wooden pegs bar the halls. There's a hammer in this forge that will flatten them... and flip anything with a shell."],
			["pip", "Lava! Don't touch the lava. That's not a tip, that's a rule."],
		])
		return true
	if g.level_id == "gallery" and not Session.flag("gallery_intro"):
		Session.set_flag("gallery_intro")
		await Story._scene(g, [
			["pip", "The Sunken Gallery... I know these halls. I KNOW them, Rook. I've been here before."],
			["vaun", "I'll hold the entrance so nothing follows you in. Go. Finish this. Or rather... don't let him finish it."],
		])
		ally(g, "")
		return true
	return false


# ------------------------------------------------------------------ the twist
static func twist(g: Game) -> void:
	g.state = "cutscene"
	g.hud.cinema(true)
	await g.get_tree().create_timer(1.0).timeout
	var bw := _npc(g, "brushwick", Vector2i(12, 26))
	var vn := _npc(g, "vaun", Vector2i(10, 27))
	await g.dialogue.say([
		["", "That night, while Canvasia celebrated..."],
		["brushwick", "Ho ho! Another toast! To Rook, to Mira, and to my prodigal apprentice!"],
		["vaun", "Master, you've said that eleven times."],
		["brushwick", "And I'll say it twelve!"],
	])
	g.music.stop()
	g.sfx.play("ghost", 0.0, 2.0)
	g.add_shake(0.4)
	var cur := _npc(g, "curator", Vector2i(10, 24))
	Fx.burst(g, cur.global_position + Vector3(0, 1.5, 0), Color(0.95, 0.9, 0.75), 40, 6.0, 0.2)
	g.env.adjustment_saturation = 0.8
	await g.dialogue.say([
		["curator", "What a charming party. Such lovely, fleeting colours. Such a shame they won't last."],
		["vaun", "That voice... It was YOU. The voice in my head, all those years. 'Colours fade. Gray never disappoints.'"],
		["curator", "Vaun, my best brush. You were nearly finished. And then this apprentice smudged you."],
		["curator", "I am the Curator. I collect worlds when they are perfect, and I frame them, so nothing in them can ever fade again."],
		["curator", "Canvasia is perfect tonight. So tonight, I begin. Starting with the old man."],
	])
	g.sfx.play("boom", 0.0)
	g.add_shake(0.6)
	Fx.burst(g, bw.global_position + Vector3(0, 1.0, 0), Color(0.9, 0.75, 0.35), 40, 6.0, 0.2)
	bw.set_framed(true)
	await g.dialogue.say([
		["brushwick", "Wh- What is this?! I can't move! I'm... I'm FLAT!"],
		["curator", "A portrait of the artist. Very nearly finished. And you, little Pip..."],
		["pip", "..."],
		["curator", "Did you think I wouldn't recognise my own brushwork? You were my very first painting that ever learned to move. Come home."],
		["pip", "N-no! I'm not yours! I'm Rook's partner!"],
		["curator", "We shall see. The frame waits for you in my gallery, under the lake. It always will."],
	])
	_poof(g, cur)
	await g.get_tree().create_timer(0.8).timeout
	_npc(g, "mira", Vector2i(13, 27))
	await g.dialogue.say([
		["mira", "BRUSHWICK! Hang on, I'll... I'll get you out of there!"],
		["brushwick", "Ho... ho. Don't fret, my girl. I've been framed before. Er, figuratively."],
		["brushwick", "Listen! The Curator's gallery is sealed with the PRIMAL PIGMENTS. Ochre sleeps in the Sandscar Ruins; Crimson in the Cinder Forge."],
		["brushwick", "The sandstorm south of the lake has lifted. The Ashen Dunes are open. Go!"],
		["mira", "This time I'm coming with you, Rook. No arguments. Okay, one argument: I'm better at ranged."],
		["vaun", "I... need time to think. To remember what he did to me. Go on without me, for now."],
	])
	_poof(g, vn, Color(0.6, 0.6, 0.65))
	Session.set_flag("act2")
	Session.set_flag("brushwick_framed")
	Session.data["ally"] = "mira"
	g.hud.cinema(false)
	g.state = "play"
	Session.save()
	g.go_to("field", Vector2i(35, 42), "ACT II: THE UNFINISHED")


# ------------------------------------------------------------------ Kestrel, the rival
static func kestrel_intro(g: Game, duel: int) -> void:
	g.state = "cutscene"
	match duel:
		1:
			await g.dialogue.say([
				["kestrel", "Stop right there, wall-walker."],
				["kestrel", "Name's Kestrel. Bounty painter. Somebody's paying very well for the apprentice with the Painted Step."],
				["mira", "Rook, she guards against sword swings from the front! Wait for her lunge and PARRY it!"],
				["kestrel", "Advice won't save you. En garde!"],
			])
		2:
			await g.dialogue.say([
				["kestrel", "You again. The Curator says you're 'an unfinished sketch'. Let's see if he's right."],
				["vaun", "Kestrel... I know that mask. He gave me one just like it."],
				["kestrel", "Shut up and draw your sword, gray man."],
			])
		_:
			await g.dialogue.say([
				["kestrel", "Last chance, Rook. Turn around. If you reach him, he'll frame you, and then he'll never let my village out."],
				["pip", "Your village?"],
				["kestrel", "...I said too much. FIGHT ME!"],
			])
	g.state = "play"


static func kestrel_defeated(g: Game, duel: int, k: Kestrel) -> void:
	Session.set_flag("kestrel%d" % duel)
	g.state = "cutscene"
	g.music.play_track(g.L["music"])
	await g.get_tree().create_timer(0.6).timeout
	match duel:
		1:
			await g.dialogue.say([
				["kestrel", "Tch... Lucky parry."],
				["mira", "Three lucky parries, actually. I counted."],
				["kestrel", "This isn't over. The Curator pays double if I bring you in framed."],
			])
		2:
			await g.dialogue.say([
				["kestrel", "Why... why do you keep winning? You're an APPRENTICE."],
				["kestrel", "He promised me. 'Bring me the wall-walker and I'll paint your village back.' He keeps them all in a frame, you know. Hundreds of them."],
				["vaun", "He promised me things too. He's a liar who believes his own lies. That's the worst kind."],
				["kestrel", "...Shut up. Just... shut up."],
			])
		_:
			Kestrel.add_mask(k.rig, false)
			await g.dialogue.say([
				["", "Kestrel's mask clatters to the floor."],
				["kestrel", "...Fine. You win. Again. You always win."],
				["kestrel", "My village is called Rookery. Funny, huh? It's hanging in his east wing, with everyone in it. My little brother too."],
				["pip", "Then come with us! We're going to break EVERY frame in here!"],
				["kestrel", "...Okay. But I'm not doing it because I like you. I'm doing it for Rookery."],
				["kestrel", "And because you need someone who can actually aim."],
			])
			Session.set_flag("kestrel_ally")
	Fx.burst(g, k.global_position + Vector3(0, 1.0, 0), Color(0.9, 0.3, 0.25), 24, 5.0, 0.14)
	k.queue_free()
	g.open_seals("kestrel%d" % duel)
	if duel == 3:
		ally(g, "kestrel")
	else:
		Pickup.spawn(g, "heart", k.global_position)
	g.state = "play"
	Session.save()


# ------------------------------------------------------------------ pigments, Vaun, Dash
static func got_pigment(g: Game, kind: String) -> void:
	g.state = "cutscene"
	g.player.hold_up(kind)
	g.sfx.play("fanfare", 0.0, -2.0)
	g.music.stop()
	Session.set_flag(kind)
	if kind == "ochre":
		await g.dialogue.say([
			["", "You got the OCHRE PIGMENT!\nIt's warm as desert sand and glows like sunset."],
			["pip", "...Rook. When I touched it, I remembered something. White walls. Golden frames. A man humming while he painted me."],
			["pip", "I was a painting once. I think... I think I really was his."],
			["mira", "Hey. Doesn't matter where you came from, Pip. You're OURS now. Rook's, I mean. Whatever."],
		])
		g.player.hold_up("")
		g.state = "play"
		Session.save()
		g.go_to("dunes", Vector2i(7, 20), "")
	else:
		await g.dialogue.say([
			["", "You got the CRIMSON PIGMENT!\nIt pulses like a heartbeat."],
			["vaun", "Both pigments. The gallery's seal will answer to them now."],
			["vaun", "But I don't know where its door is. The Curator never let me see it. Someone in the village must have been carrying his letters..."],
		])
		g.player.hold_up("")
		g.state = "play"
		Session.save()
		# the forge erupts: run for the exit!
		g.start_chases("crimson")


static func vaun_joins(g: Game) -> void:
	Session.set_flag("vaun_join")
	g.state = "cutscene"
	var vn := _npc(g, "vaun", Vector2i(10, 22))
	Fx.burst(g, vn.global_position + Vector3(0, 1, 0), Color(0.6, 0.6, 0.65), 20, 4.0, 0.12)
	await g.dialogue.say([
		["vaun", "Rook. I've remembered. The forge in the mountain: I built his frames there. I know its halls."],
		["mira", "And we're just supposed to trust the guy who kidnapped me?"],
		["vaun", "No. You're supposed to watch me. Closely. Someone needs to watch the village anyway, and Brushwick's frame."],
		["mira", "...Fine. But if you hurt Rook I'll paint a moustache on you while you sleep. A BAD one."],
		["vaun", "Fair. Rook, let me teach you something first. You walk in walls. Have you ever tried coming OUT of one swinging?"],
	])
	await g.give("ink_strike", true)
	await g.dialogue.say([
		["vaun", "Merge into a wall, wait for them to come close, then press A. They never see it coming."],
		["vaun", "The Cinder Forge lies east, past the lava. A crystal switch on the far bank opens the gate. Your ring can reach it."],
	])
	_poof(g, vn, Color(0.6, 0.6, 0.65))
	ally(g, "vaun")
	g.state = "play"
	Session.save()


static func dash_confession(g: Game) -> void:
	Session.set_flag("dash_confessed")
	g.state = "cutscene"
	g.hud.cinema(true)
	var dn := _npc(g, "dash", Vector2i(36, 40))
	var mr := _npc(g, "mira", Vector2i(33, 41))
	await g.get_tree().create_timer(0.6).timeout
	await g.dialogue.say([
		["dash", "R-Rook! Wait! I have to tell you something. Before I lose my nerve. Or my legs. Mostly my nerve."],
		["dash", "Every week, a letter came for a 'C.' Gold envelope, no stamp. And every week I carried one back, to a post box... at the bottom of Mirror Lake."],
		["dash", "He paid me in paint. Lots of paint. I thought he was just a really, REALLY private art collector."],
		["mira", "Wait. A gray man found me in the crypt because someone told him where I'd gone..."],
		["dash", "...That was me. I wrote it in a letter. I didn't know what he'd do. I'm so sorry, Mira."],
		["mira", "..."],
		["mira", "You absolute- ...You're going to deliver mail to my house for FREE. For a YEAR."],
		["dash", "Two years! Three! And here: this is the key he sent me for the lake post box. The lake bridge seal will open for it, and for your pigments."],
		["vaun", "The Sunken Gallery. It's under the lake bridge."],
		["dash", "Go get him, Rook! I'll... deliver some good news for a change."],
	])
	Session.set_flag("gallery_open")
	_poof(g, dn, Color(0.4, 0.6, 0.9))
	_poof(g, mr, Color(0.9, 0.5, 0.8))
	g.hud.cinema(false)
	g.state = "play"
	Session.save()
	g.go_to("field", Vector2i(26, 41), "The seal on the lake bridge has broken!")


# ------------------------------------------------------------------ in-dungeon scenes
static func scene(g: Game, id: String) -> void:
	if Session.flag("scene_" + id):
		return
	Session.set_flag("scene_" + id)
	match id:
		"pip_portrait":
			await Story._scene(g, [
				["", "A small portrait hangs alone on the wall. Its plaque reads: 'STUDY OF A PAINT SPRITE. Unfinished.'"],
				["pip", "That's me. Before I could move. He painted me to be his little assistant... to hold his brushes forever."],
				["pip", "Then one day I wiggled. Just a little. And it felt so GOOD, Rook. So I wiggled right out of the frame and flew away."],
				["kestrel", "...So that's why he wants you back. You're the one painting that got away."],
				["pip", "Unfinished, he calls it. But I like being unfinished. It means I can still change!"],
			])
		"rookery":
			await Story._scene(g, [
				["", "A huge canvas fills the wall: a tiny village, perfectly still. Tiny people mid-wave, mid-laugh, mid-step."],
				["kestrel", "Rookery... Hang on, Tam. Big sister's almost there."],
			])
		"rematch":
			await Story._scene(g, [
				["pip", "The Hall of Frames. These are copies of everyone you've beaten! He's been PAINTING you, Rook."],
				["kestrel", "Fan club or stalker? Hard to tell with this guy."],
			])
		"curator_door":
			await Story._scene(g, [
				["curator", "Welcome, welcome. Mind the floors; they're freshly varnished."],
				["curator", "You've brought my sprite home. How thoughtful. Your frame is ready, apprentice. Gilded, of course."],
				["pip", "We're not here to be framed! We're here to UN-frame everyone!"],
			])


# ------------------------------------------------------------------ the end of Act II
static func curator_defeated(g: Game) -> void:
	g.state = "cutscene"
	g.music.stop()
	await g.get_tree().create_timer(1.0).timeout
	var cur := _npc(g, "curator", g.cell_of(g.player.global_position) + Vector2i(0, -3))
	await g.dialogue.say([
		["curator", "My frames... cracking. All my perfect, finished worlds..."],
		["curator", "Don't you see? Unfinished things can be ruined. Spoiled. Forgotten. I only wanted to keep them safe."],
		["pip", "But unfinished things can still get BETTER. You never let anything get better."],
		["curator", "...Better. I had forgotten that word."],
		["", "The Curator's colours drain away like water down a drain. Then the gallery groans..."],
		["kestrel", "Water! The lake's coming in! RUN!"],
	])
	_poof(g, cur, Color(0.95, 0.9, 0.75))
	g.state = "play"
	Session.save()
	# the flood chase is defined in the gallery's level data
	var esc := Collapse.new()
	esc.setup(g.L["escape"])
	g.add_child(esc)
	esc._begin()


static func finale(g: Game) -> void:
	Session.set_flag("finale")
	Session.set_flag("brushwick_framed", false)
	g.state = "cutscene"
	g.hud.cinema(true)
	g.env.adjustment_saturation = 1.25
	await g.get_tree().create_timer(1.0).timeout
	await g.dialogue.say([
		["", "Rook bursts out of Mirror Lake, soaked. Across Canvasia, frames crack like eggshells."],
		["brushwick", "I'M ROUND AGAIN! Ho ho! Look at me! Three whole dimensions!"],
		["mira", "You did it, Rook. You actually did it. ...We did it."],
		["kestrel", "Rookery is back. Tam is back. Everyone's back. I... thank you. Don't make it weird."],
		["vaun", "Master. The voice is gone. For the first time in years, it's quiet in my head."],
		["brushwick", "Then fill it with colour, my boy. Fill it with colour."],
		["dash", "Special delivery! A letter for Rook, from... everyone!"],
		["", "'Thank you for not finishing us.'"],
		["pip", "Rook? Can I stay unfinished? With you?"],
		["", "Rook nods."],
		["pip", "Then let's go find something new to paint!"],
	])
	Session.set_flag("ending2")
	Session.data["ally"] = ""
	Session.save()
	g.music.play_track("ending")
	await g.menu.show_credits()
	g.hud.cinema(false)
	g.music.play_track("field")
	g.state = "play"
	g.hud.toast("THE END... for now. Bounties, hues and heart pieces still wait out there!", 4.0)


# ------------------------------------------------------------------ bounties
const BOUNTIES := {
	"gary": ["Big Gary", "a brute who sits on the Paint Spring path like he owns it", "field"],
	"pinchy": ["Sir Pinchy", "a scorpion with an attitude, out in the Ashen Dunes", "dunes"],
	"fred": ["Frostbite Fred", "a wolf who howls off-key on Frostpeak", "peaks"],
	"dusty": ["Dusty Dave", "a knight who never cleans his armour, deep in the Sandscar Ruins", "ruins"],
	"annie": ["Anvil Annie", "a brute who hammers too loud in the Cinder Forge", "forge"],
}


static func champion_defeated(g: Game, id: String, _pos: Vector3) -> void:
	Session.set_flag("champ_" + id)
	var name: String = BOUNTIES[id][0] if BOUNTIES.has(id) else id
	g.sfx.play("fanfare", 0.0, -8.0)
	g.hud.toast("BOUNTY: %s defeated! Report to Marshal Moss." % name, 3.0)
	Session.save()


static func moss(g: Game) -> void:
	var done := 0
	var paid := int(Session.data.get("bounties_paid", 0))
	for id in BOUNTIES:
		if Session.flag("champ_" + id):
			done += 1
	if paid == 0 and done == 0 and not Session.flag("moss_met"):
		Session.set_flag("moss_met")
		await g.dialogue.say([
			["moss", "Howdy, partner. Marshal Moss. I keep the peace in Brushwick Village. Mostly from this chair."],
			["moss", "Five varmints are glowing GOLD out there: champions, tougher than any regular monster. Each one's got a bounty."],
			["moss", "Whup 'em and come see me. 30 paint drops each, and something special if you get all five."],
		])
	var owed := done - paid
	if owed > 0:
		Session.data["bounties_paid"] = done
		await g.dialogue.say([["moss", "Well I'll be! %d bounty%s. Here's your reward, partner." % [owed, "" if owed == 1 else " claims"]]])
		g.add_coins(30 * owed)
		g.sfx.play("coin", 0.0)
		if done >= BOUNTIES.size() and not Session.flag("bounty_heart"):
			Session.set_flag("bounty_heart")
			await g.dialogue.say([["moss", "All five! Canvasia's safer than a kitten in a sock drawer. Take this, I've been sittin' on it. Literally."]])
			await g.give("heart_piece", true)
	var lines := []
	for id in BOUNTIES:
		var b: Array = BOUNTIES[id]
		lines.append("%s %s: %s" % ["[X]" if Session.flag("champ_" + id) else "[ ]", b[0], b[1]])
	await g.dialogue.say([["moss", "Wanted board:\n" + "\n".join(lines)]])
	Session.save()
