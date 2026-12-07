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
	var dir = DirAccess.open(dictPath)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while (file_name != ""):
		dropdown.add_item(file_name)
		file_name = dir.get_next()
	dropdown.select(1)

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
		output.add_text(" is only in the NWL dictionary...")

func _on_info_pressed() -> void:
	output.clear()
	output.add_text(OriginalText)

func _on_unique_pressed() -> void:
	output.clear()
	for word in other.uniques:
		output.add_text(word)
		output.newline()

func _on_option_button_item_selected(index: int) -> void:
	var text = dropdown.get_item_text(index)
	if text == "CUSTOM":
		fileSelect.popup()
	else:
		other = load(dictPath + "/" + text)

func _on_file_dialog_file_selected(path: String) -> void:
	other = parseHelper.ParseFull(path, nwl)
