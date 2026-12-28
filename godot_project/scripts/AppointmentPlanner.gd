extends RefCounted

const CLOCK := {"drei Uhr":900,"Viertel nach drei":915,"halb vier":930,"Viertel vor vier":945}

static func matches(candidate: Dictionary, available: Array) -> bool:
	for slot in available:
		if candidate.get("day") == slot.day and candidate.get("minute") == slot.minute and candidate.get("place") == slot.place:
			return true
	return false
