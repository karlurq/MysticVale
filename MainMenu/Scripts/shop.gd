extends Node2D

@onready var currency_label: Label = get_node_or_null("VBoxContainer/CurrencyLabel")
@onready var item_list: ItemList = get_node_or_null("VBoxContainer/ItemList")

var shop_items = [
	{"name": "Health Potion", "price": 10, "id": "health_potion"},
	{"name": "Stamina Potion", "price": 15, "id": "stamina_potion"},
	{"name": "Sword Upgrade", "price": 50, "id": "sword_upgrade"},
	{"name": "Armor Upgrade", "price": 75, "id": "armor_upgrade"}
]

func _ready() -> void:
	# Connect to GameState signals if available
	if GameState:
		GameState.currency_changed.connect(_on_currency_changed)
		GameState.inventory_changed.connect(_on_inventory_changed)
	
	# Setup shop items
	setup_shop_items()
	update_currency_display()

func setup_shop_items() -> void:
	if not item_list:
		return
	
	item_list.clear()
	for item in shop_items:
		var text = "%s - %d coins" % [item.name, item.price]
		item_list.add_item(text)

func update_currency_display() -> void:
	if currency_label and GameState:
		currency_label.text = "Currency: %d" % GameState.currency

func _on_currency_changed(new_value: int) -> void:
	update_currency_display()

func _on_inventory_changed(item_id: String, new_count: int) -> void:
	# Update display if needed
	pass

func _on_buy_button_pressed() -> void:
	if not item_list or not GameState:
		return
	
	var selected_items = item_list.get_selected_items()
	if selected_items.is_empty():
		print("No item selected")
		return
	
	var selected_index = selected_items[0]
	if selected_index >= shop_items.size():
		return
	
	var item = shop_items[selected_index]
	if GameState.spend_currency(item.price):
		GameState.add_item(item.id, 1)
		print("Bought %s for %d coins" % [item.name, item.price])
	else:
		print("Not enough currency!")

func _on_back_pressed() -> void:
	var path = "res://MainMenu/Scenes/Options/MainMenu.tscn"
	if not ResourceLoader.exists(path):
		path = "res://MainMenu.tscn"
	get_tree().change_scene_to_file(path)
