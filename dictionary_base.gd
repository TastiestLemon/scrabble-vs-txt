extends Resource
class_name DictBase
@export var words: PackedStringArray
@export var count: PackedInt32Array
@export var uniques: PackedStringArray

func Search(toFind: String) -> int:
	var low: int = 0;
	var high: int = words.size() - 1
	while low <= high:
		var center = low + (high - low) / 2;
		if words[center] == toFind:
			return center
		if words[center] < toFind:
			low = center + 1
		else:
			high = center - 1
	return -1
