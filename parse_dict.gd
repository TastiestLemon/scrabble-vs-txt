extends Node

@export var nwl: DictBase
const startPath: String = "C:/Users/ellio/Downloads/scrabbleTexts"
var parseHelper: ParseHelper = ParseHelper.new()

func ParseNWL():
	var write = DictBase.new()
	var file = FileAccess.open("res://nwl2023.txt", FileAccess.READ)
	while not file.eof_reached():
		var word = file.get_line()
		if word.length() > 1 and word.length() <= 15:
			write.words.append(word)
			write.count.append(1)
	ResourceSaver.save(write, "res://nwl2023.tres")

func ParseDirectory(path: String):
	var dir = DirAccess.open(startPath + "/" + path)
	var dictionary: Dictionary = {}
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while (file_name != ""):
		if dir.current_is_dir():
			ParseDirectory(path + "/" + file_name)
		else:
			var appendDict = ParseFile(path + "/" + file_name)
			for word in appendDict:
				if dictionary.has(word):
					dictionary[word] += appendDict[word]
				else:
					dictionary[word] = appendDict[word]
		file_name = dir.get_next()
	var output = parseHelper.WriteDictionary(path, dictionary, nwl)
	path = path.replace("/","_").get_basename()
	ResourceSaver.save(output, "res://dictionary/" + path + ".tres")

func ParseFile(path: String):
	var dictionary: Dictionary = parseHelper.Parse(startPath + "/" + path)
	var output = parseHelper.WriteDictionary(path, dictionary, nwl)
	path = path.replace("/","_").get_basename()
	ResourceSaver.save(output, "res://dictionary/" + path + ".tres")
	return dictionary

func _ready() -> void:
	#ParseNWL()
	var dir = DirAccess.open(startPath)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while (file_name != ""):
		if dir.current_is_dir():
			ParseDirectory(file_name)
		file_name = dir.get_next()
