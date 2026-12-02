extends RefCounted
class_name PieceLooks

## Graybox colors and sizes. The level JSON stays in the spec's schema;
## look-up is only presentation.

const STYLES := {
	"book": {"size": Vector2(210, 140), "color": Color("c45c26"), "broken": false, "spill": false},
	"cookbook": {"size": Vector2(200, 140), "color": Color("c45c26"), "broken": false, "spill": false},
	"towel": {"size": Vector2(190, 100), "color": Color("3d8eb9"), "broken": false, "spill": false},
	"mug": {"size": Vector2(120, 140), "color": Color("f7f4ef"), "broken": true, "spill": false},
	"lemon": {"size": Vector2(110, 100), "color": Color("f2c230"), "broken": false, "spill": false},
	"spatula": {"size": Vector2(180, 70), "color": Color("de6b48"), "broken": false, "spill": false},
	"bowl": {"size": Vector2(170, 110), "color": Color("7d9a78"), "broken": true, "spill": false},
	"cup": {"size": Vector2(110, 130), "color": Color("e8d5c4"), "broken": true, "spill": false},
	"cutting_board": {"size": Vector2(250, 130), "color": Color("d7a15e"), "broken": false, "spill": false},
	"onion": {"size": Vector2(110, 110), "color": Color("c472b8"), "broken": false, "spill": false},
	"foil_box": {"size": Vector2(150, 90), "color": Color("c0c6cc"), "broken": false, "spill": false},
	"stool": {"size": Vector2(200, 150), "color": Color("8d5a3b"), "broken": false, "spill": false},
	"mixing_bowl": {"size": Vector2(180, 120), "color": Color("6a8caf"), "broken": false, "spill": false},
	"side_plate": {"size": Vector2(150, 150), "color": Color("d9efe8"), "broken": true, "spill": false},
	"dinner_plate": {"size": Vector2(180, 180), "color": Color("f4f1ea"), "broken": true, "spill": false},
	"dish_brush": {"size": Vector2(70, 170), "color": Color("3f8f6b"), "broken": false, "spill": false},
	"jar_a": {"size": Vector2(90, 140), "color": Color("c0392b"), "broken": false, "spill": false},
	"jar_b": {"size": Vector2(90, 140), "color": Color("e0a100"), "broken": false, "spill": false},
	"jar_c": {"size": Vector2(90, 140), "color": Color("6b4c2a"), "broken": false, "spill": false},
	"spoon": {"size": Vector2(170, 46), "color": Color("e6d5a8"), "broken": false, "spill": false},
	"phone": {"size": Vector2(90, 160), "color": Color("2c3e50"), "broken": false, "spill": false},
	"banana": {"size": Vector2(70, 150), "color": Color("f4d35e"), "broken": false, "spill": false},
	"napkin": {"size": Vector2(160, 100), "color": Color("f2e2c4"), "broken": false, "spill": false},
	"chair": {"size": Vector2(180, 160), "color": Color("6b4f3a"), "broken": false, "spill": false},
	"jam_jar": {"size": Vector2(100, 140), "color": Color("a32030"), "broken": false, "spill": true},
	"loaf": {"size": Vector2(170, 100), "color": Color("c48a4a"), "broken": false, "spill": false},
	"pan": {"size": Vector2(210, 70), "color": Color("4a4e57"), "broken": false, "spill": false},
}


static func style_for(piece_id: String) -> Dictionary:
	if STYLES.has(piece_id):
		return STYLES[piece_id]
	return {
		"size": Vector2(160, 120),
		"color": Color("888888"),
		"broken": false,
		"spill": false,
	}


static func text_on(color: Color) -> Color:
	var lum := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	if lum > 0.62:
		return Color("1c1916")
	return Color("fffaf3")
