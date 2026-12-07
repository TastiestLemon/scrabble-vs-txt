extends Node

@export var nwl: DictBase
@export var other: DictBase
@export var keyboard: Keyboard
@export var output: RichTextLabel
@export var dropdown: OptionButton
@export var fileSelect: FileDialog

@onready var OriginalText = output.text
const dictPath = "res://Dictionary"
var parseHelper: ParseHelper = ParseHelper.new()

func _ready() -> void:
	var resources = ResourceLoader.list_directory(dictPath)
	for file_name in resources:
		dropdown.add_item(file_name)
	dropdown.select(1)
	get_tree().root.files_dropped.connect(files_dropped)

func files_dropped(files: PackedStringArray):
	for path in files:
		_on_file_dialog_file_selected(path)
		return

func _on_keyboard_on_edit() -> void:
	var toFind = keyboard.output.text.to_lower()
	var inNWL = nwl.Search(toFind)
	var inOther = other.Search(toFind)
	output.clear()
	if inNWL >= 0:
		if inOther >= 0:
			output.add_text("SHARED! x2")
		else:
			output.add_text("BORING! x1")
	elif inOther >= 0:
		output.add_text("UNIQUE! x3")
	else:
		output.add_text("Invalid. x0")
		return
	output.newline()
	output.add_text("\"" + toFind.to_upper() + "\"")
	if inOther >= 0:
		var otherCount = other.count[inOther]
		output.add_text(" appears " + str(otherCount) + " time")
		if otherCount > 1:
			output.add_text("s")
		output.add_text(" in the original text.")
	else:
		output.add_text(" is only in NASPA Word List 2023...")

func _on_info_pressed() -> void:
	output.clear()
	output.add_text(OriginalText)

func _on_unique_pressed() -> void:
	output.clear()
	for word in other.uniques:
		output.add_text(word)
		output.newline()

var selecting = false
func _on_option_button_item_selected(index: int) -> void:
	if index == 0:
		if not selecting:
			fileSelect.popup()
	else:
		var text = dropdown.get_item_text(index)
		other = load(dictPath + "/" + text)
		_on_unique_pressed()

func _on_file_dialog_file_selected(path: String) -> void:
	dropdown.set_item_text(0, "CUSTOM " + path)
	selecting = true
	dropdown.select(0)
	selecting = false
	other = parseHelper.ParseFull(path, nwl)
	if other.words.size() == 0:
		output.clear()
		output.add_text("INVALID PATH")
		output.newline()
		output.add_text(path)
		output.newline()
		output.add_text("only TXT files are supported!")
		return
	_on_unique_pressed()

func _on_texture_button_pressed() -> void:
	OS.shell_open("https://www.scrabbleplayers.org")
