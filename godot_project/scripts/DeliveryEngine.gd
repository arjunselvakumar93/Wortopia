extends RefCounted

var destinations: Dictionary
var deliveries: Dictionary

func _init(destination_registry: Dictionary, delivery_catalog: Dictionary) -> void:
	destinations = destination_registry
	deliveries = delivery_catalog

static func valid_address(address: Variant) -> bool:
	if not address is Dictionary:
		return false
	for field in ["street", "town"]:
		if not address.get(field) is String or address[field].strip_edges().is_empty():
			return false
	var number = address.get("number")
	var postal_code = address.get("postal_code")
	return number is int and number > 0 and postal_code is String and postal_code.length() == 5 and postal_code.is_valid_int() and postal_code[0] != "+" and postal_code[0] != "-"

func validate() -> bool:
	for id in destinations:
		var destination = destinations[id]
		if not destination is Dictionary or not valid_address(destination.get("address")):
			return false
		if not destination.get("recipients") is Array or destination.recipients.is_empty():
			return false
		if not destination.recipients.all(func(recipient): return recipient is String and not recipient.is_empty()):
			return false
	for id in deliveries:
		var delivery = deliveries[id]
		if not delivery is Dictionary or not destinations.has(delivery.get("destination")):
			return false
		if delivery.get("recipient") not in destinations[delivery.destination].recipients:
			return false
	return true

func restore_completed(raw: Variant, issued: Array) -> Array:
	var completed: Array = []
	if raw is Array:
		for id in raw:
			if id is String and deliveries.has(id) and id in issued and id not in completed:
				completed.append(id)
	return completed

func attempt(id: String, destination: String, recipient: String, issued: Array, completed: Array) -> String:
	if id not in issued or not deliveries.has(id):
		return "not-issued"
	if id in completed:
		return "already-delivered"
	var delivery: Dictionary = deliveries[id]
	if destination != delivery.destination:
		return "wrong-destination"
	if recipient != delivery.recipient:
		return "wrong-recipient"
	completed.append(id)
	return "delivered"
