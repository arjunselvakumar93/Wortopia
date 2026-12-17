extends RefCounted

static func validate(nodes: Dictionary, endpoints: Array) -> bool:
	for id in nodes:
		var node: Dictionary = nodes[id]
		if node.get("choices",[]).is_empty():
			return false
		for choice in node.choices:
			if not nodes.has(choice.next) and choice.next not in endpoints:
				return false
	return true

static func show_node(game, npc: String, node: Dictionary, follow: Callable) -> void:
	var choices: Array = []
	for choice in node.choices:
		choices.append([choice.text,follow.bind(choice.next)])
	game.dialogue(npc,node.de,node.en,choices)
