extends SceneTree

const Rail = preload("res://scripts/RailTimetable.gd")

func _init() -> void:
	var original := Rail.service("re-202")
	var revised := Rail.service("re-202","bergdorf-delay")
	var checks := [
		original.departure == 630 and original.platform == 2,
		revised.departure == 640 and revised.arrival == 680 and revised.platform == 3,
		revised.arrival - revised.departure == 40,
		Rail.service("rb-101","bergdorf-delay") == Rail.service("rb-101"),
		Rail.service("re-202") == original,
		Rail.service("missing").is_empty(),
		Rail.clock(630) == "10:30",
		Rail.ticket_total("re-202","one-way",3) == 1350,
		Rail.ticket_total("re-202","return",3) == 2700,
		Rail.ticket_total("re-202","one-way",0) == -1,
	]
	var required := {"route":"re-202","kind":"one-way","passengers":3,"day":"saturday"}
	var ticket := required.duplicate()
	ticket.payment = "card"
	checks.append(Rail.ticket_error(ticket,required) == "")
	ticket.passengers = 1
	checks.append(Rail.ticket_error(ticket,required) == "passengers")
	for key in ["route","kind","day"]:
		var wrong := required.duplicate()
		wrong.payment = "card"
		wrong[key] = "unknown"
		checks.append(Rail.ticket_error(wrong,required) == key)
	ticket = required.duplicate()
	ticket.payment = "unknown"
	checks.append(Rail.ticket_error(ticket,required) == "payment")
	checks.append(Rail.service("re-202","unknown").is_empty())
	var failures := checks.count(false)
	print("RESULT: %d rail checks; %d failures" % [checks.size(),failures])
	quit(1 if failures else 0)
