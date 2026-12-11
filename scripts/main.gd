extends Node

const TitleScene = preload("res://scenes/title.tscn")
const SelectScene = preload("res://scenes/level_select.tscn")
const HostScene = preload("res://scenes/level_host.tscn")

var _layer: CanvasLayer
var _screen: Node
var _music: AudioStreamPlayer


func _ready() -> void:
	_start_music()
	_layer = CanvasLayer.new()
	add_child(_layer)
	show_title()


func _start_music() -> void:
	var stream = load("res://audio/music.wav")
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = -1
	_music = AudioStreamPlayer.new()
	_music.stream = stream
	_music.volume_db = -16.0
	add_child(_music)
	if stream:
		_music.play()


func show_title() -> void:
	var title := TitleScene.instantiate()
	title.play_pressed.connect(_play_first)
	title.select_pressed.connect(show_level_select)
	title.quit_pressed.connect(func() -> void: get_tree().quit())
	_swap(title)


func show_level_select() -> void:
	var select := SelectScene.instantiate()
	select.level_chosen.connect(show_level)
	select.back_pressed.connect(show_title)
	_swap(select)


func show_level(level: Dictionary) -> void:
	if level.is_empty():
		show_level_select()
		return
	var host := HostScene.instantiate()
	host.exit_to_select.connect(show_level_select)
	host.restart_level.connect(func() -> void: show_level(level))
	host.play_level.connect(show_level)
	_swap(host)
	host.start_level(level)


func _play_first() -> void:
	var state := get_node_or_null("/root/GameState")
	if state == null or state.levels.is_empty():
		return
	show_level(state.first_level())


func _swap(next: Node) -> void:
	if _screen:
		_screen.queue_free()
	_screen = next
	_layer.add_child(next)
