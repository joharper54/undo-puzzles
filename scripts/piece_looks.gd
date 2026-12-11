extends RefCounted
class_name PieceLooks

## Sizes and materials for the illustrated pieces.
## The level JSON stays in the spec schema. This file is only presentation.

const STYLES := {
	"book": {"size": Vector2(228, 152), "kind": "book", "broken": false, "spill": false, "tint": Color.WHITE},
	"cookbook": {"size": Vector2(220, 148), "kind": "book", "broken": false, "spill": false, "tint": Color.WHITE},
	"towel": {"size": Vector2(200, 108), "kind": "towel", "broken": false, "spill": false, "tint": Color.WHITE},
	"mug": {"size": Vector2(128, 156), "kind": "mug", "broken": true, "spill": false, "tint": Color.WHITE},
	"lemon": {"size": Vector2(124, 104), "kind": "lemon", "broken": false, "spill": false, "tint": Color.WHITE},
	"spatula": {"size": Vector2(196, 72), "kind": "spatula", "broken": false, "spill": false, "tint": Color.WHITE},
	"bowl": {"size": Vector2(176, 112), "kind": "bowl", "broken": true, "spill": false, "tint": Color.WHITE},
	"cup": {"size": Vector2(116, 140), "kind": "cup", "broken": true, "spill": false, "tint": Color.WHITE},
	"cutting_board": {"size": Vector2(260, 128), "kind": "board", "broken": false, "spill": false, "tint": Color.WHITE},
	"onion": {"size": Vector2(112, 120), "kind": "onion", "broken": false, "spill": false, "tint": Color.WHITE},
	"foil_box": {"size": Vector2(156, 92), "kind": "foil", "broken": false, "spill": false, "tint": Color.WHITE},
	"stool": {"size": Vector2(200, 168), "kind": "stool", "broken": false, "spill": false, "tint": Color.WHITE},
	"mixing_bowl": {"size": Vector2(188, 124), "kind": "mixing_bowl", "broken": false, "spill": false, "tint": Color.WHITE},
	"side_plate": {"size": Vector2(158, 72), "kind": "plate", "broken": true, "spill": false, "tint": Color("d7efe6")},
	"dinner_plate": {"size": Vector2(196, 86), "kind": "plate", "broken": true, "spill": false, "tint": Color("f4efe6")},
	"dish_brush": {"size": Vector2(72, 176), "kind": "brush", "broken": false, "spill": false, "tint": Color.WHITE},
	"jar_a": {"size": Vector2(108, 158), "kind": "jar", "broken": false, "spill": false, "tint": Color("d24b3a")},
	"jar_b": {"size": Vector2(108, 158), "kind": "jar", "broken": false, "spill": false, "tint": Color("e0a31a")},
	"jar_c": {"size": Vector2(108, 158), "kind": "jar", "broken": false, "spill": false, "tint": Color("5c4636")},
	"spoon": {"size": Vector2(176, 52), "kind": "spoon", "broken": false, "spill": false, "tint": Color.WHITE},
	"phone": {"size": Vector2(84, 164), "kind": "phone", "broken": false, "spill": false, "tint": Color.WHITE},
	"banana": {"size": Vector2(156, 96), "kind": "banana", "broken": false, "spill": false, "tint": Color.WHITE},
	"napkin": {"size": Vector2(168, 108), "kind": "napkin", "broken": false, "spill": false, "tint": Color.WHITE},
	"chair": {"size": Vector2(176, 186), "kind": "chair", "broken": false, "spill": false, "tint": Color.WHITE},
	"jam_jar": {"size": Vector2(108, 150), "kind": "jam", "broken": false, "spill": true, "tint": Color.WHITE},
	"loaf": {"size": Vector2(176, 100), "kind": "loaf", "broken": false, "spill": false, "tint": Color.WHITE},
	"pan": {"size": Vector2(220, 96), "kind": "pan", "broken": false, "spill": false, "tint": Color.WHITE},
}


static func style_for(piece_id: String) -> Dictionary:
	if STYLES.has(piece_id):
		return STYLES[piece_id]
	return {
		"size": Vector2(160, 120),
		"kind": "book",
		"broken": false,
		"spill": false,
		"tint": Color.WHITE,
	}
