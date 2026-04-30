extends Node


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
var VALID_PLAYER_TYPES = ["player_basic"]
var PLAYER_POINTS_LOOKUP = {
	"player_basic": 3
}

func get_player_type(instance):
	var player_type = "player_basic"
	if instance: 
		var temp = instance.get_name()
		temp = temp.substr(0, len(str(temp))-3)
		if temp in VALID_PLAYER_TYPES:
			player_type = temp;
	return player_type

func add_points_on_person_completion(score, instance):
	var player_type = get_player_type(instance)
	var points_to_add = PLAYER_POINTS_LOOKUP[player_type]
	return score + points_to_add
	
func remove_points_on_person_violation(score, instance):
	var player_type = get_player_type(instance)
	var points_to_remove = PLAYER_POINTS_LOOKUP[player_type]
	return score - points_to_remove

#What is the minimum number of stalls between people?
func find_minimum_degree_separation(list):
	var min = -1
	var last_person = 0
	for i in range(list.size()):
		if (list[i] && i>0) || i==list.size()-1:
			if i-last_person < min || min<0:
				min = i-last_person
			last_person = i 
	return min
	

#What is the maxiumum numer of stalls between people? 
func find_maximum_degree_separation(list): 
	var max = -1
	var last_person = 0
	for i in range(list.size()):
		if (list[i] && i>0) || i==list.size()-1:
			if i-last_person > max:
				max = i-last_person
			last_person = i 
	return max
	
func does_option_exist_to_not_have_neighbor(list):
	var list_size = list.size()
	if list_size > 2:
		return (not list[0] && not list[1]) || (not list[list_size-2] and not list[list_size-1])
	else:
		return false
		
func exclude_neighbors(invalid_urinals):
	var invalids_to_add = []
	for i in range(invalid_urinals.size()):
		if i>0 && invalid_urinals[i-1]:
			invalids_to_add.push_back(i)
		if i<invalid_urinals.size()-1 && invalid_urinals[i]:
			invalids_to_add.push_back(i+1)
	return invalids_to_add
	

#support_for is a dict of extra features ex: 
#{obsticles:true}
func detect_violation(urinals_state, selection): 
	# issue violation if this option is occupied
	if urinals_state[selection].occupied:
		return true
	# issue violation advanced: 
	var invalid_urinals = urinals_state.map(func(i):return i.occupied)
	var min_degrees_of_separation = find_minimum_degree_separation(invalid_urinals)
	var max_degrees_of_separation = find_maximum_degree_separation(invalid_urinals)
	
	# if min_degrees_of_Separation is 1, no need to edit invalid_urinals; pick any urinal user wants
	# if min_degrees_of_separation is 2:
	var has_open_ends = does_option_exist_to_not_have_neighbor(invalid_urinals)
	if has_open_ends:
		var invalids_to_add = exclude_neighbors(invalid_urinals)
		for index in invalids_to_add:
			invalid_urinals[index] = true
	#if no open ends, than any spot will do. no need to mark invalid
	
	# if there is enough space for a new person to stand without having neighbors, mark existing persons' neighbors as invalid
	if max_degrees_of_separation>=3:
		var invalids_to_add = exclude_neighbors(invalid_urinals)
		for index in invalids_to_add:
			invalid_urinals[index] = true
	
	print("invalid_urinals")
	print(invalid_urinals)
	return invalid_urinals[selection];
	
func round_to_dec(num, digit):
	return round(num * pow(10.0, digit)) / pow(10.0, digit)

#Backup: 
#func detect_violation(urinals_state, selection): 
	# issue violation if this option is occupied
#	if urinals_state[selection].occupied:
#		return true
	# issue violation advanced: 
#	var invalid_urinals = urinals_state.map(func(i):return i.occupied)
#	var min_degrees_of_separation = find_minimum_degree_separation(invalid_urinals)
#	var max_degrees_of_separation = find_maximum_degree_separation(invalid_urinals)
	#print("min: ", min_degrees_of_separation)
	#print("max: ", max_degrees_of_separation)
	
	# if min_degrees_of_Separation is 1, no need to edit invalid_urinals; pick any urinal user wants
	# if min_degrees_of_separation is 2:
#	var has_open_ends = does_option_exist_to_not_have_neighbor(invalid_urinals)
#	if has_open_ends:
#		var invalids_to_add = exclude_neighbors(invalid_urinals)
#		for index in invalids_to_add:
#			invalid_urinals[index] = true
	#if no open ends, than any spot will do. no need to mark invalid
	
	# if there is enough space for a new person to stand without having neighbors, mark existing persons' neighbors as invalid
#	if max_degrees_of_separation>=3:
#		var invalids_to_add = exclude_neighbors(invalid_urinals)
#		for index in invalids_to_add:
#			invalid_urinals[index] = true
	
	#print("invalid_urinals")
	#print(invalid_urinals)
#	return invalid_urinals[selection];
	
