extends Node
var inventory = {}

func add_item(item_name:String,quantity: int = 1):
	if inventory.has(item_name):
		inventory[item_name]+=quantity
	else :
		inventory[item_name]=quantity
	print("inventory",inventory)
	
func remove_item(item_name:String,quantity: int = 1) ->bool:
	if inventory.has(item_name) and inventory[item_name]>=quantity:
		inventory[item_name]-=quantity
		if inventory[item_name]<=0:
			inventory.erase(item_name)
		return true
	return false
	
func has_item(item_name:String)->bool:
	return inventory.has(item_name)and inventory[item_name]>0

func get_item_count(item_name:String)->int:
	return inventory.get(item_name,0)
	
