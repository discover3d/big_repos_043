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
	
func isInvalidStall(urinal):
	return urinal.occupied or urinal.instant_fail
	
func all_trues_check(total, val):
	return total && val
	

# generates invalid list marking off all surrounding-person-urinals
func generate_liberal_invalids(urinals_state):
	var temp_invalid_list = urinals_state.map(func(i):return isInvalidStall(i))
	for index in range(urinals_state.size()):
		if urinals_state[index].occupied:
			#already done : cross out this index in temp arr
			if index+1 <urinals_state.size():
				temp_invalid_list[index+1] = true
			if index-1 >-1:
				temp_invalid_list[index-1] = true
	return temp_invalid_list;
	
	
func are_there_any_empty_spots_not_immediately_next_to_a_person(urinals_state):
	var temp_invalid_list = generate_liberal_invalids(urinals_state)
	# are there any free spots?
	var all_filled_spaces = temp_invalid_list.reduce(all_trues_check, true)
	return false if all_filled_spaces else true
		

#support_for is a dict of extra features ex: 
#{obsticles:true}
func detect_violation(urinals_state, selection): 
	# issue violation if this option is occupied
	if urinals_state[selection].occupied or urinals_state[selection].instant_fail:
		return true
		
	
	# issue violation advanced: 
	var invalid_urinals = urinals_state.map(func(i):return isInvalidStall(i))
	var has_ideal_spots = are_there_any_empty_spots_not_immediately_next_to_a_person(urinals_state)
	if has_ideal_spots:
		#cross out the next-to-person-spots
		invalid_urinals = generate_liberal_invalids(urinals_state)
	# if no ideal spots use the invalids marked upon invalid_urinals declaration

	print("invalid_urinals")
	print(invalid_urinals)
	return invalid_urinals[selection];
	
func round_to_dec(num, digit):
	return round(num * pow(10.0, digit)) / pow(10.0, digit)

