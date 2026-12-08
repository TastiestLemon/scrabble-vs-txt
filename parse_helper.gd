extends RefCounted
class_name ParseHelper

func WriteDictionary(dict: Dictionary, nwl: DictBase) -> DictBase:
	var write = DictBase.new()
	var keys: PackedStringArray = dict.keys()
	keys.sort()
	write.words.resize(keys.size())
	write.count.resize(keys.size())
	for i in keys.size():
		write.words[i] = keys[i]
		write.count[i] = dict[keys[i]]
		if nwl.Search(keys[i]) == -1:
			write.uniques.append(keys[i].to_upper())
	return write

func AddWordToDict(word: String, dict: Dictionary):
	if word.length() <= 1 or word.length() > 15:
		return
	if dict.has(word):
		dict[word] += 1
	else:
		dict[word] = 1

func Parse(path: String) -> Dictionary:
	var dictionary: Dictionary = {}
	if path.get_extension() != "txt":
		print(path.get_extension())
		return dictionary
	var file = FileAccess.open(path, FileAccess.READ)
	while not file.eof_reached():
		var line = file.get_line().to_lower()
		var word = ""
		var contraction = false
		for letter in line:
			if letter == "'" or letter == "-":
				contraction = true
			elif letter < "a" or letter > "z":
				if not contraction:
					AddWordToDict(word, dictionary)
				contraction = false
				word = ""
			else:
				word += letter
		if not contraction:
			AddWordToDict(word, dictionary)
		contraction = false
	return dictionary

func ParseFull(path: String, nwl: DictBase) -> DictBase:
	return WriteDictionary(Parse(path), nwl)
