extends Node

@export var nwl: DictBase
const startPath: String = "C:/Users/ellio/Downloads/scrabbleTexts"

func ParseNWL():
	var write = DictBase.new()
	var file = FileAccess.open("res://nwl2023.txt", FileAccess.READ)
	while not file.eof_reached():
		var word = file.get_line()
		if word.length() > 1 and word.length() <= 15:
			write.words.append(word)
			write.count.append(1)
	ResourceSaver.save(write, "res://nwl2023.tres")

func WriteDictionary(path: String, dict: Dictionary):
	var write = DictBase.new()
	var keys: PackedStringArray = dict.keys()
	keys.sort()
	write.words.resize(keys.size())
	write.count.resize(keys.size())
	for i in keys.size():
		write.words[i] = keys[i]
		write.count[i] = dict[keys[i]]
		if nwl.Search(keys[i]) == -1:
			write.uniques.append(keys[i])
	path = path.replace("/","_").get_basename()
	ResourceSaver.save(write, "res://dictionary/" + path + ".tres")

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
	WriteDictionary(path, dictionary)

func ParseFile(path: String):
	var file = FileAccess.open(startPath + "/" + path, FileAccess.READ)
	var dictionary: Dictionary = {}
	# "[^a-zA-Z]" implies all letters not between a-z or A-Z
	var onlyLetters = RegEx.create_from_string("[^a-zA-Z]")
	while not file.eof_reached():
		var line = file.get_line().to_lower()
		var words = line.split(" ", false)
		for word in words:
			if word.contains("'") or word.contains("-"):
				continue
			word = onlyLetters.sub(word, "", true)
			if word.length() <= 1 or word.length() > 15:
				continue
			if dictionary.has(word):
				dictionary[word] += 1
			else:
				dictionary[word] = 1
	WriteDictionary(path, dictionary)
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
