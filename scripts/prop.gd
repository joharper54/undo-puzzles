extends Node2D

const ArtScript = preload("res://scripts/kitchen_art.gd")

const KINDS := {
	"fruit_bowl": "fruit_bowl",
	"kettle": "kettle",
	"canister": "canister",
	"plant": "plant",
	"soap": "soap",
	"toaster": "toaster",
	"salt": "jar",
}

const BOXES := {
	"fruit_bowl": Vector2(180, 110),
	"kettle": Vector2(150, 156),
	"canister": Vector2(92, 132),
	"plant": Vector2(130, 160),
	"soap": Vector2(108, 68),
	"toaster": Vector2(168, 124),
	"salt": Vector2(70, 100),
}


func setup(prop: Dictionary) -> void:
	var prop_id := str(prop.get("id", ""))
	var pose: Dictionary = prop.get("pose", {})
	position = Vector2(float(pose.get("x", 0)), float(pose.get("y", 0)))
	rotation_degrees = float(pose.get("rot_deg", 0))
	z_as_relative = false
	z_index = int(pose.get("z", 0))
	var kind: String = KINDS.get(prop_id, "")
	if kind == "":
		return
	var art = ArtScript.new()
	art.kind = kind
	art.box = BOXES.get(prop_id, Vector2(120, 80))
	art.intact = 1.0
	if prop_id == "salt":
		art.tint = Color("f7f3ec")
		art.fill = 0.8
	add_child(art)
