extends Node
## All written content: rooms, documents, clues, items, dialogue and objectives.
## Keeping prose out of scenes makes continuity auditable in one place.

const ROOMS := {
	"01": {"name": "The Entrance", "epithet": "Where the letter waited", "memory": "mem_letter"},
	"02": {"name": "The Family Hall", "epithet": "A photograph with a missing person", "memory": "mem_family"},
	"03": {"name": "The Kitchen", "epithet": "Someone has been cooking", "memory": "mem_kitchen"},
	"04": {"name": "The Dining Room", "epithet": "A table set for thirteen", "memory": "mem_dining"},
	"05": {"name": "The Library", "epithet": "Twelve rooms in the register", "memory": "mem_library"},
	"06": {"name": "The Study", "epithet": "A locked drawer", "memory": "mem_1932"},
	"07": {"name": "The Bedroom", "epithet": "The bed is still warm", "memory": "mem_bedroom"},
	"08": {"name": "The Portrait Room", "epithet": "The same man, every decade", "memory": "mem_portraits"},
	"09": {"name": "The Storeroom", "epithet": "Keys to rooms that do not exist", "memory": "mem_keys"},
	"10": {"name": "The Prayer Room", "epithet": "The markings answer the grove", "memory": "mem_prayer"},
	"11": {"name": "The Upper Room", "epithet": "Thirteen names for twelve rooms", "memory": "mem_upper"},
	"12": {"name": "The Empty Room", "epithet": "A chair facing the wall", "memory": "mem_chair"},
}
const THIRTEENTH := {"name": "The Thirteenth Room", "epithet": "It has been waiting"}

const CLUES := {
	"mem_letter": {"title": "The Unsigned Letter", "doc": "doc_letter"},
	"mem_family": {"title": "The Missing Person", "doc": "doc_family_portrait"},
	"mem_kitchen": {"title": "Still Warm", "doc": "doc_still_warm"},
	"mem_dining": {"title": "Thirteen Places", "doc": "doc_thirteen_places"},
	"mem_library": {"title": "The House Register", "doc": "doc_register"},
	"mem_1932": {"title": "The 1932 Photograph", "doc": "doc_1932"},
	"mem_bedroom": {"title": "The Occupied Bed", "doc": "doc_bedroom"},
	"mem_portraits": {"title": "The Same Face", "doc": "doc_portraits"},
	"mem_keys": {"title": "Keys Without Doors", "doc": "doc_keys"},
	"mem_prayer": {"title": "The Markings", "doc": "doc_markings"},
	"mem_upper": {"title": "Thirteen Names", "doc": "doc_names"},
	"mem_chair": {"title": "The Chair", "doc": "doc_chair"},
}

const ITEMS := {
	"item_letter": {"name": "The Letter", "desc": "Folded paper, softened by the monsoon. The signature is only an initial: K."},
	"item_brass_key": {"name": "Small Brass Key", "desc": "Warm from the rice jar. The bit is cut for a small lock — a drawer, perhaps."},
	"item_iron_key": {"name": "Iron Key", "desc": "Green with age. Too heavy for a door; it belongs to a chest."},
	"item_rear_key": {"name": "Rear Door Key", "desc": "Long, black iron, worn bright at the grip. Someone has used it recently."},
	"item_photo": {"name": "The 1932 Photograph", "desc": "The family before the house. The old man is in it. So, now, are you."},
	"item_torn": {"name": "Torn Photograph", "desc": "Half a photograph. Someone has been torn out of it, carefully, from the side."},
	"item_diary": {"name": "Family Diary", "desc": "The entries stop in 1932, then begin again in a different hand."},
	"item_lantern": {"name": "Hurricane Lantern", "desc": "The glass is sooted. It still holds a flame."},
}

const OBJECTIVES := {
	"ch3": "The letter asked you to return. Search the twelve rooms and remember what the house remembers.",
	"ch3_done": "Twelve rooms. Twelve memories. The courtyard is waiting.",
	"ch4": "A door has appeared at the end of the north corridor.",
	"ch4_talk": "The old man is waiting in the thirteenth room.",
	"ch4_photo": "Look at the photograph on the table.",
	"ch5": "The house has changed. Find a way out.",
	"ch5_chair": "The front of the house will not let you leave. The chair in the empty room is waiting.",
	"ch5_rear": "The key fits the rear door in the kitchen.",
	"ch5_out": "Do not look back.",
	"ch5_boat": "Push the boat out.",
}

const DOCS := {
	"doc_letter": {
		"title": "A Letter, Unsigned",
		"kind": "letter",
		"clue": "mem_letter",
		"item": "item_letter",
		"body": "To the one who left,\n\nThe monsoon has taken the road again. The house is still standing. Twelve rooms are entered in the old register, and the courtyard has not been swept since you went away. Come before the last rain. The door will be open.\n\nThere is something I have kept for you. I think you already know what it is.\n\n— K.",
		"note": "The paper smells of camphor and wet earth. The handwriting leans forward, as if hurrying.",
	},
	"doc_family_portrait": {
		"title": "The Family, Before the House",
		"kind": "photo",
		"image": "res://assets/generated/photos/family_portrait.png",
		"clue": "mem_family",
		"body": "Eleven people, arranged by height and obligation. One face has been scratched out with something sharp — not once, but again and again, until the paper gave way.\n\nAt the edge of the group stands an old man in a pale mundu. He is the only one not looking at the camera. He is looking at the empty space beside him.",
		"note": "The frame is newer than the photograph. Someone reframed it long after the family was gone.",
	},
	"doc_still_warm": {
		"title": "Still Warm",
		"kind": "note",
		"clue": "mem_kitchen",
		"body": "A clay pot of rice, covered with a banana leaf. The pot is warm. Two brass tumblers stand on the sill, one filled, one empty.\n\nThere is no fire in the hearth. There has been no fire in this hearth for a long time.\n\nIn the rice jar beside the stove, your fingers close around something small and metal.",
		"note": "The kitchen smells of cooked rice and rain. Your stomach turns before your mind does.",
	},
	"doc_thirteen_places": {
		"title": "Thirteen Places",
		"kind": "note",
		"clue": "mem_dining",
		"body": "The long table has been laid for thirteen. Thirteen leaf-plates. Thirteen brass tumblers. Thirteen folded napkins, each with a different initial embroidered in white thread.\n\nThe house records speak of twelve rooms and eleven family members. You count the places again.\n\nThirteen. Someone has set a place for the house itself.",
		"note": "The last plate is still wet. The water has not dried.",
	},
	"doc_register": {
		"title": "The House Register",
		"kind": "book",
		"clue": "mem_library",
		"body": "A ledger bound in dark cloth. The survey is dated 1931.\n\nGround floor: Entrance. Family Hall. Kitchen. Dining Room. Library. Study. Prayer Room. Storeroom. Upper Room. Bedroom. Portrait Room. Empty Room.\n\nTwelve rooms. The count is repeated in the margin, as if the surveyor did not trust it.\n\nBeneath the last entry, in a different ink and a much later hand:\n\n“The thirteenth is not written. It writes.”",
		"note": "The final note is pressed so hard the pen has torn the paper.",
	},
	"doc_1932": {
		"title": "The 1932 Photograph",
		"kind": "photo",
		"image": "res://assets/generated/photos/photo_1932.png",
		"clue": "mem_1932",
		"item": "item_photo",
		"body": "The family stands before the tharavadu. The date is written in the corner in white ink: 1932.\n\nThe old man is there, at the centre. He wears the same pale mundu he wore in the hall tonight. His face has not changed.\n\nTwo people have been scratched out. Beside the old man is a gap in the arrangement — a space kept open, as though someone stepped away for a moment and the photographer did not wait.\n\nThe house behind them has thirteen doors.",
		"note": "You have seen this photograph before. You are certain of it. You cannot remember where.",
	},
	"doc_1932_revealed": {
		"title": "The Photograph, Again",
		"kind": "photo",
		"image": "res://assets/generated/photos/photo_1932_revealed.png",
		"body": "You turn the photograph over. The old man is gone.\n\nHe is not missing from the picture. He has been replaced. You stand at the centre of the family, in his place, in his pale mundu, with your hands folded the way his were folded. The two people who were scratched out are back. They are looking at you.\n\nThe date in the corner is still 1932.\n\nBehind the group, the house has thirteen doors.",
		"note": "The paper is warm. Somewhere in the room, a chair is empty.",
	},
	"doc_bedroom": {
		"title": "The Occupied Bed",
		"kind": "note",
		"clue": "mem_bedroom",
		"body": "The bed is unmade. The pillow still holds the shape of a head. A pair of wire spectacles rests on the nightstand, folded neatly, beside a glass of water with a fly in it.\n\nOn the floor, a child's wooden boat has been placed exactly in the centre of the rug.\n\nYou do not remember owning a boat like that. Your hands do.",
		"note": "The sheets are cold now, but the shape in the pillow is fresh.",
	},
	"doc_portraits": {
		"title": "The Same Face",
		"kind": "photo",
		"image": "res://assets/generated/photos/portrait_1932.png",
		"clue": "mem_portraits",
		"body": "Five portraits hang in a row. The frames change with the decades; the face does not.\n\n1932. 1948. 1961. 1979. 1994.\n\nThe old man looks out from each one with the same patient expression, the same white moustache, the same hands folded over the same pale mundu. In the last portrait, the background is this room.\n\nThe sixth frame is empty. Its hook is warm.",
		"note": "The glass in the empty frame reflects you. For a moment, you are standing beside him.",
	},
	"doc_keys": {
		"title": "Keys Without Doors",
		"kind": "note",
		"clue": "mem_keys",
		"body": "Hundreds of keys hang from nails in the storeroom wall: brass, iron, bone, wood. Some are labelled with room numbers. Some are labelled with names.\n\nOne label reads: THE ROOM THAT IS NOT DRAWN.\n\nBehind the trunks, an iron-bound chest sits against the wall. Its lock is old and green. Something shifts inside it when you touch the lid — once, lightly, like a held breath.",
		"note": "None of the keys on the wall fit the chest. One of them is warm.",
	},
	"doc_markings": {
		"title": "The Markings",
		"kind": "note",
		"clue": "mem_prayer",
		"body": "The prayer room is small and very dark. A brass lamp burns without oil. Behind it, the wall has been marked with symbols cut deep into the laterite.\n\nYou have seen them before — on the trees at the kaavu, on the stone at the pond. Here they are arranged in a circle. In the centre of the circle is a door, drawn in soot.\n\nThe lamp is warm. The flame does not move when you breathe.",
		"note": "The symbols are not a prayer. They are a plan.",
	},
	"doc_names": {
		"title": "Thirteen Names",
		"kind": "note",
		"clue": "mem_upper",
		"body": "The upper room is an archive. Ledgers, letters, bundles of palm-leaf records tied with string. The rain sounds very close here.\n\nOn the east wall, thirteen names have been carved into the plaster. Twelve are crossed through with a single line. The thirteenth is not crossed out.\n\nYou read it twice before you understand that it is your own name. You have never told anyone in this house your name.",
		"note": "The carving is old. The plaster around it has healed over the edges.",
	},
	"doc_chair": {
		"title": "The Chair",
		"kind": "note",
		"clue": "mem_chair",
		"body": "The empty room contains one chair, placed in the centre of the floor and turned to face the wall.\n\nThe seat is worn smooth. The arms are worn brighter. The floor around it is covered in pale scuff marks, as though the chair has been moved back and forth many times, always returning to exactly this spot.\n\nThe wall it faces is blank except for a faint rectangle, the colour of old plaster, where something used to hang.",
		"note": "When you stand behind the chair, you can see the shape of a person in the dust. It is your size.",
	},
	"doc_clock": {
		"title": "The Grandfather Clock",
		"kind": "note",
		"body": "The clock in the Family Hall has not been wound in decades. Its hands are stopped at 11:47.\n\nAs you watch, the minute hand moves. One tick. Then another.\n\nThe sound does not come from inside the clock. It comes from the courtyard.",
		"note": "11:59. The clock has no pendulum.",
	},
	"doc_diary": {
		"title": "The Family Diary",
		"kind": "book",
		"body": "Most of the diary is water-stained beyond reading. One entry survives, dated the same week as the photograph.\n\n“He came back again today. Amma would not let him past the veranda. She says he is not family. He says he is only waiting for the picture to be finished. He asked after the child.”\n\nBeneath it, in a cramped and much older hand:\n\n“The child is not to be told.”",
		"note": "The last page has been torn out. The tear is fresh.",
	},
	"doc_torn": {
		"title": "The Torn Photograph",
		"kind": "photo",
		"image": "res://assets/generated/photos/torn_photo.png",
		"body": "Half a photograph, torn from the right side. Two people remain: a woman in a pale saree, and beside her a figure in dark clothes whose face has been lost to the tear.\n\nOn the back, in pencil:\n\n“Not him. Not yet.”\n\nThe handwriting is the same as the letter that brought you here.",
		"note": "The missing half was removed carefully. Not torn in anger — cut away, as if to protect someone.",
	},
	"doc_mirror": {
		"title": "The Covered Mirror",
		"kind": "note",
		"body": "A tall mirror in a teak frame, covered with a bedsheet. The sheet is grey with dust except at the bottom, where it has been lifted and dropped many times.\n\nYou do not lift it. In the dark glass beneath the hem, something takes a breath at the same moment you do.",
	},
	"doc_toy": {
		"title": "A Wooden Boat",
		"kind": "note",
		"body": "A toy boat, carved from a single piece of teak. The sail is missing. On the hull, in a child's careful letters: YOURS.\n\nYou turn it over. On the underside, in the same hand but much older: STILL YOURS.",
	},
	"doc_watch": {
		"title": "A Stopped Watch",
		"kind": "note",
		"body": "A man's wristwatch, face cracked, hands stopped at twelve o'clock. The strap is worn through in the same place yours wears through.\n\nOn the back, engraved: FOR THE ONE WHO RETURNS.",
	},
	"doc_brickdoor": {
		"title": "The Other Door",
		"kind": "note",
		"body": "The door on the far wall has no handle on this side. You push it anyway.\n\nIt opens onto brick. Not a wall behind the door — brick, packed tight and old, filling the frame from top to bottom. The house has no other side.\n\nYou close it. When you turn around, the room is exactly as it was.",
	},
	"doc_final_letter": {
		"title": "The Letter Beneath the Chair",
		"kind": "letter",
		"body": "If you are reading this, you have already returned.\n\nI have written this many times. Each time I mean to leave it somewhere you will not find it. Each time I leave it where you will.\n\nDo not look for the door you came through. It is not yours. The picture is not finished. When the old man asks you to stay, tell him you have only come to finish the picture.\n\nThe key was in my hand when I wrote this. I am sorry it is you again.\n\n—",
		"note": "The paper is new. The ink is fresh. The handwriting is yours. You have never written this letter.",
	},
	"doc_final_photo": {
		"title": "Thank You for Coming Back",
		"kind": "photo",
		"image": "res://assets/generated/photos/photo_ending.png",
		"body": "The old man is gone. You stand alone before the tharavadu, in the place he used to hold.\n\nBehind you, where there should be a wall, there is a thirteenth door.\n\nOn the back of the photograph, in your handwriting:\n\n“Thank you for coming back.”",
	},
}

const DIALOGUE_OLDMAN := {
	"start": {"speaker": "The Old Man", "text": "You took longer than I expected.", "next": "menu"},
	"menu": {"speaker": "You", "text": "The lantern makes a small circle of the room. He sits outside it.", "choices": [
		{"text": "Who are you?", "next": "who"},
		{"text": "How long have you lived here?", "next": "howlong"},
		{"text": "Did you write the letter?", "next": "letter"},
		{"text": "What do you want from me?", "next": "want"},
	]},
	"who": {"speaker": "The Old Man", "text": "That depends on who is asking.", "next": "menu2"},
	"howlong": {"speaker": "The Old Man", "text": "Long enough to know when someone is coming back.", "next": "menu2"},
	"letter": {"speaker": "The Old Man", "text": "You already know the answer. You never remember.", "next": "menu2"},
	"want": {"speaker": "The Old Man", "text": "Nothing. I am only waiting for you to finish.", "next": "finish"},
	"menu2": {"speaker": "You", "text": "He waits. The rain has stopped somewhere above the ceiling.", "choices": [
		{"text": "Have we met before?", "next": "met"},
		{"text": "What is this room?", "next": "room"},
		{"text": "What do you want from me?", "next": "want"},
	]},
	"met": {"speaker": "The Old Man", "text": "You ask that every time.", "next": "menu2"},
	"room": {"speaker": "The Old Man", "text": "It is the room you kept for yourself. You only ever visit it at the end.", "next": "menu2"},
	"finish": {"speaker": "You", "text": "Finish what?", "next": "picture"},
	"picture": {"speaker": "The Old Man", "text": "The picture. Look at it.", "event": "oldman_done", "end": true},
}

const ENDING := {
	"walk": "The rain takes your face like a hand. Behind you, the house does not make a sound.",
	"boat": "An empty boat waits at the water. It is the same boat that brought you. You do not remember tying it.",
	"voice": "You will find your way back.",
	"pocket": "Halfway across, you feel paper in your pocket. You do not remember putting it there.",
	"thanks": "Thank you for coming back.",
	"wait": "Now we wait.",
	"final": "Some mysteries do not end when you escape them.",
}

# ---------------------------------------------------------------- helpers
func room(room_id: String) -> Dictionary:
	return ROOMS.get(room_id, THIRTEENTH)

func room_name(room_id: String) -> String:
	return str(room(room_id).get("name", "The House"))

func room_epithet(room_id: String) -> String:
	return str(room(room_id).get("epithet", ""))

func doc(doc_id: String) -> Dictionary:
	return DOCS.get(doc_id, {})

func doc_title(doc_id: String) -> String:
	return str(doc(doc_id).get("title", "Untitled"))

func doc_body(doc_id: String) -> String:
	return str(doc(doc_id).get("body", ""))

func doc_image(doc_id: String) -> String:
	return str(doc(doc_id).get("image", ""))

func doc_clue(doc_id: String) -> String:
	return str(doc(doc_id).get("clue", ""))

func doc_item(doc_id: String) -> String:
	return str(doc(doc_id).get("item", ""))

func doc_note(doc_id: String) -> String:
	return str(doc(doc_id).get("note", ""))

func clue_title(clue_id: String) -> String:
	var c: Dictionary = CLUES.get(clue_id, {})
	return str(c.get("title", "A Memory"))

func clue_doc(clue_id: String) -> String:
	var c: Dictionary = CLUES.get(clue_id, {})
	return str(c.get("doc", ""))

func item_name(item_id: String) -> String:
	var i: Dictionary = ITEMS.get(item_id, {})
	return str(i.get("name", item_id))

func item_desc(item_id: String) -> String:
	var i: Dictionary = ITEMS.get(item_id, {})
	return str(i.get("desc", ""))

func objective_for(key: String) -> String:
	return str(OBJECTIVES.get(key, ""))

func photo_path() -> String:
	match GameState.photo_state:
		"revealed":
			return "res://assets/generated/photos/photo_1932_revealed.png"
		"ending":
			return "res://assets/generated/photos/photo_ending.png"
		_:
			return "res://assets/generated/photos/photo_1932.png"

func hint() -> String:
	if GameState.chapter >= 5:
		if not GameState.has_item("item_rear_key"):
			return "The empty room. The chair faces the wall. Look beneath it."
		return "The kitchen. The rear door has not been opened in years."
	if GameState.chapter == 4:
		return "The old man answers questions. He does not answer them directly."
	if not GameState.has_item("item_photo"):
		if GameState.has_item("item_brass_key"):
			return "The study desk. The small brass key."
		return "The study drawer is locked. The kitchen keeps small things in the rice."
	return "There are rooms you have not remembered yet. The journal counts twelve."
