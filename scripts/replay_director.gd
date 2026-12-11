extends Node

signal phase_changed(phase: String)

var playing := false


## Hold, snap to the restored kitchen, collapse in reverse replay order,
## hold on the wreck, then rewind in replay order.
func play_cinematic(pieces: Dictionary, replay_order: Array, whoosh: AudioStreamPlayer = null) -> void:
	playing = true
	phase_changed.emit("hold")
	await get_tree().create_timer(0.35).timeout
	for id in replay_order:
		pieces[str(id)].snap_restored()
	phase_changed.emit("forward")
	var forward: Array = []
	for i in range(replay_order.size() - 1, -1, -1):
		forward.append(replay_order[i])
	for id in forward:
		var piece = pieces[str(id)]
		piece.play_collapse(0.35)
		await piece.motion_finished
	phase_changed.emit("wreck")
	await get_tree().create_timer(0.4).timeout
	phase_changed.emit("rewind")
	for id in replay_order:
		var piece = pieces[str(id)]
		piece.play_rewind()
		if whoosh and whoosh.stream:
			whoosh.pitch_scale = randf_range(0.94, 1.08)
			whoosh.play()
		await piece.motion_finished
	phase_changed.emit("done")
	playing = false
