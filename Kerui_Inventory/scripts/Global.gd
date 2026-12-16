extends Node

var playerRef = null


func _exit_tree():
	if playerRef != null:
		pushToJSONDB(playerRef.items)


func pushToJSONDB(array):
	var json_push = {
		"items": [],
		"max_hp": playerRef.max_hp,
		"hp": playerRef.hp,
		"max_energy": playerRef.max_energy,
		"energy": playerRef.energy
	}

	for item in array:
		json_push["items"].append({
			"name": item.getName(),
			"id": item.getId(),
			"description": item.getDescription()
		})

	var converted_json = JSON.stringify(json_push)

	var file_ref = FileAccess.open(
		"res://Kerui_Inventory/data/playerInventory.json",
		FileAccess.WRITE
	)

	if file_ref == null:
		push_error("Unable to save player data.")
		return

	file_ref.store_string(converted_json)
	file_ref.close()


func pullFromJSONDB():
	var arrayOfItemsFromDB = []

	var file = FileAccess.open(
		"res://Kerui_Inventory/data/playerInventory.json",
		FileAccess.READ
	)

	if file == null:
		push_error("Unable to read player data.")
		return arrayOfItemsFromDB

	var dictFromFile = file.get_as_text()
	file.close()

	var jsonReader = JSON.new()
	var error = jsonReader.parse(dictFromFile)

	if error != OK:
		push_error("Failed to parse playerInventory.json")
		return arrayOfItemsFromDB

	var data = jsonReader.data

	# Load HP, including compatibility with old saves.
	var max_hp = data.get("max_hp", 10)
	var hp = data.get("hp", 10)
	var energy = data.get("energy", 10)
	var max_energy = data.get("max_energy", 10)
	
	hp = clampi(hp, 0, max_hp)
	
	var playerStats = [max_hp, hp, energy, max_energy]
	# Load inventory.
	for item in data["items"]:
		arrayOfItemsFromDB.append(
			gameItems.new(item["name"], item["id"])
		)

	return [arrayOfItemsFromDB, playerStats]
