extends Control

## Player inventory management
class_name InventorySystem

@onready var inventory_grid = $InventoryGrid
@onready var item_description = $ItemDescription

var selected_item: String = ""
var max_slots: int = 20

signal inventory_updated

func _ready() -> void:
	GameManager.instance.coins_changed.connect(update_ui)
	update_ui()
	set_visible(false)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		toggle_inventory()
		get_tree().root.set_input_as_handled()

func toggle_inventory() -> void:
	visible = !visible
	if visible:
		update_ui()

func update_ui() -> void:
	if inventory_grid:
		inventory_grid.clear()
		for item_id in GameManager.instance.inventory:
			var quantity = GameManager.instance.inventory[item_id]
			inventory_grid.add_item(item_id + " x" + str(quantity))

func add_item(item_id: String, quantity: int = 1) -> bool:
	if len(GameManager.instance.inventory) >= max_slots and item_id not in GameManager.instance.inventory:
		return false
	GameManager.instance.add_inventory_item(item_id, quantity)
	inventory_updated.emit()
	update_ui()
	return true

func remove_item(item_id: String, quantity: int = 1) -> bool:
	var removed = GameManager.instance.remove_inventory_item(item_id, quantity)
	if removed:
		inventory_updated.emit()
		update_ui()
	return removed

func get_item_count(item_id: String) -> int:
	return GameManager.instance.inventory.get(item_id, 0)
