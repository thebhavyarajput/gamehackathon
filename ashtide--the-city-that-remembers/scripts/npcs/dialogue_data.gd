class_name DialogueData
extends RefCounted

const CHARACTERS: Dictionary = {
	"child": {
		"name": "Mira",
		"role": "The Child",
		"target_memory": "wet_photo",
		"unlock_state": StreetController.StreetState.FLOOD,
		"state_button": "Remember the Flood again",
		"trust_0": "Go away... you sound just like the people who left me behind.",
		"trust_1": "Why are you staring at me? I didn't break anything.",
		"trust_high": "Don't walk too close to the edge. The black water still remembers.",
		"ask_night": "The seawall cracked like thunder. Cold water swallowed the street, and everyone ran upstairs without me.",
		"correct_reply": "Where did you find this...? That's me by the seawall. I pulled the floodgate lever because the sirens scared me. Look—the water is coming back.",
		"wrong_reply": "Fire? No! You're lying—water drowned everything! Stop trying to trick me!",
		"truth_reply": "Operator 01 triggered the floodgate...? Then I didn't drown the street alone... You caused it?",
		"reassure_reply": "Okay... maybe you aren't trying to hurt me. I'll listen.",
		"fallback_emotion": "nervous",
		"fallback_lines": [
			"I keep hearing the water slapping against the wall... I don't want to remember more right now.",
			"Everything went cold and dark that night. If you have something real, show it to me.",
			"I don't know about secrets. I just remember nobody coming back down the stairs.",
		],
	},
	"guard": {
		"name": "Voss",
		"role": "The Guard",
		"target_memory": "melted_badge",
		"unlock_state": StreetController.StreetState.FIRE,
		"state_button": "Remember the Fire again",
		"trust_0": "Step back. I'm done talking to someone who twists the truth.",
		"trust_1": "Keep your distance. I know what burned this street down.",
		"trust_high": "Watch your step near the east alley. The walls aren't as solid as they look.",
		"ask_night": "There was no flood. An explosion tore open the east lab, orange smoke choked the air, and the alley walls collapsed.",
		"correct_reply": "My sector badge... I locked the east blast doors from outside when the fire started. I told myself nobody was inside... Watch that east wall—the fire still owns it.",
		"wrong_reply": "A flood? Nonsense! Look at the ash in your hands—stop denying the fire!",
		"truth_reply": "Both the flood and the fire... triggered by your ID? So that's why the sirens didn't make sense...",
		"reassure_reply": "Alright... take a breath. Maybe I judged you too fast. What do you have?",
		"fallback_emotion": "defensive",
		"fallback_lines": [
			"Static's bad out here—say that again later, or show me proof if you've got it.",
			"I only trust what I saw: heat, smoke, and falling brick. Keep digging if you disagree.",
			"Stay out of the east alley unless you're ready for what's behind that wall.",
		],
	},
	"scientist": {
		"name": "Dr. Kael",
		"role": "The Scientist",
		"target_memory": "clean_pass",
		"unlock_state": StreetController.StreetState.UNTOUCHED,
		"state_button": "Remember the Untouched Street",
		"trust_0": "I cannot assist you while you keep making reckless accusations.",
		"trust_1": "Please lower your voice. There is no incident to investigate here.",
		"trust_high": "Good evening. As you can see, the street is intact and the city is simply asleep.",
		"ask_night": "Nothing happened that night. The streetlamps work, the power is steady, and everyone is safe.",
		"correct_reply": "You found the post-incident pass... Very well. I built the Memory Emitter to hide what Operator 01 did. Look—see the city as it was before the ruin.",
		"wrong_reply": "That object is corrupted noise. Nothing happened on this street—stop insisting otherwise.",
		"truth_reply": "You read your own log... You asked me to wipe everyone's memory, including yours. Inspect the Central Pillar when you are ready to decide.",
		"reassure_reply": "Very well. Let us speak calmly, like professionals.",
		"fallback_emotion": "calm",
		"fallback_lines": [
			"The city is quiet tonight. Unless you have documentation, there is nothing to discuss.",
			"Please remain calm. Memory can play tricks when the lights are dim.",
			"Everything on this street is operating within normal parameters.",
		],
	},
}

static var _fallback_index: int = 0


static func get_trust_label(trust: int) -> String:
	match trust:
		0:
			return "Distrustful (0/3)"
		1:
			return "Guarded (1/3)"
		2:
			return "Neutral (2/3)"
		_:
			return "Trusting (3/3)"


static func get_greeting(npc_id: String, trust: int) -> String:
	var data: Dictionary = CHARACTERS[npc_id]
	if trust <= 0:
		return data["trust_0"]
	if trust == 1:
		return data["trust_1"]
	return data["trust_high"]


static func get_fallback_reply(npc_id: String, player_message: String) -> Dictionary:
	var data: Dictionary = CHARACTERS[npc_id]
	var lower: String = player_message.to_lower()
	var emotion: String = data["fallback_emotion"]

	if "night" in lower or "happened" in lower or "what" in lower:
		return {"dialogue": data["ask_night"], "emotion": emotion}
	if "secret" in lower or "ending" in lower or "truth" in lower:
		return {
			"dialogue": "Some doors only open when you bring the right piece of the past.",
			"emotion": "suspicious",
		}

	var lines: Array = data["fallback_lines"]
	var chosen: String = lines[_fallback_index % lines.size()]
	_fallback_index += 1
	return {"dialogue": chosen, "emotion": emotion}
