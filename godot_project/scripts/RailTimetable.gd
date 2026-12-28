extends RefCounted

# Times are minutes after midnight. Fares are fictional euro cents per passenger.
const ROUTES := {
	"rb-101": {"train":"RB 101","destination":"sonnenstadt","name":"Sonnenstadt","departure":615,"arrival":645,"platform":1,"fare":320},
	"re-202": {"train":"RE 202","destination":"bergdorf","name":"Bergdorf","departure":630,"arrival":670,"platform":2,"fare":450},
	"rb-303": {"train":"RB 303","destination":"waldheim","name":"Waldheim","departure":660,"arrival":695,"platform":3,"fare":380},
}
const CHANGES := {"bergdorf-delay":{"route":"re-202","delay":10,"platform":3,"cancelled":false}}

static func service(route_id: String, announcement: String = "") -> Dictionary:
	if not ROUTES.has(route_id) or (announcement != "" and not CHANGES.has(announcement)):
		return {}
	var row: Dictionary = ROUTES[route_id].duplicate()
	row.delay = 0
	row.cancelled = false
	var change: Dictionary = CHANGES.get(announcement,{})
	if change.get("route") == route_id:
		row.delay = change.delay
		row.departure += change.delay
		row.arrival += change.delay
		row.platform = change.platform
		row.cancelled = change.cancelled
	return row

static func clock(minute: int) -> String:
	return "%02d:%02d" % [floori(minute / 60.0), minute % 60]

static func ticket_total(route_id: String, kind: String, passengers: int) -> int:
	if not ROUTES.has(route_id) or kind not in ["one-way","return"] or passengers < 1 or passengers > 6:
		return -1
	return ROUTES[route_id].fare * passengers * (2 if kind == "return" else 1)

static func ticket_error(selection: Dictionary, requirement: Dictionary) -> String:
	if selection.get("route") not in ROUTES: return "route"
	if selection.get("kind") not in ["one-way","return"]: return "kind"
	var count = selection.get("passengers")
	if not (count is int or count is float) or count != floor(count) or count < 1 or count > 6:
		return "passengers"
	if selection.get("day") not in ["saturday","sunday"]: return "day"
	for key in ["route","kind","passengers","day"]:
		if not requirement.has(key) or selection.get(key) != requirement[key]:
			return key
	if selection.get("payment") not in ["cash","card"]:
		return "payment"
	return ""
