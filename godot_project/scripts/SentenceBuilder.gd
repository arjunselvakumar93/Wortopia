extends RefCounted

static func answer(tiles: Array, selected: Array) -> String:
	var words := PackedStringArray()
	for index in selected:
		words.append(tiles[index])
	var result := " ".join(words)
	return result.left(1).to_upper() + result.substr(1)

static func accepts(tiles: Array, selected: Array, variants: Array) -> bool:
	return selected.size() == tiles.size() and answer(tiles,selected) in variants

static func restore(value: Variant, tile_count: int) -> Array:
	var selected := []
	if value is Array:
		for index in value:
			if (index is int or index is float) and index == floor(index) and index >= 0 and index < tile_count and int(index) not in selected:
				selected.append(int(index))
	return selected
