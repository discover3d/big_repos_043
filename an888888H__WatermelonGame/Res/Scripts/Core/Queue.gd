# Queue.gd
class Queue:
	var elements = []
	
	func enqueue(item):
		elements.append(item)
	
	func dequeue():
		if elements.size() > 0:
			return elements.pop_front()
		return null
	
	func is_empty():
		return elements.size() == 0
	
	func get_size():
		return elements.size()
	
	func peek():
		if elements.size() > 0:
			return elements[0]
		return null
