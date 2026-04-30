# WatermelonGame
The project runs on Godot, version 3.6. 

The main scene is Loading.tscn. For local testing, comment out line 6 in Loading.gd and uncomment line 7 to run it directly.  

~~~~
func _ready():
	connect_init()
	open_wait()
#	request_game_info()
	on_get_game_info(user_dic)

~~~~  


To debug with the frontend, comment out line 7 and uncomment line 6. Then, package the project as H5 for debugging.

~~~~
func _ready():
	connect_init()
	open_wait()
	request_game_info()
#	on_get_game_info(user_dic)

~~~~  

## How to export as HTML5

Open the Godot H5 build template: C:\Users\user\AppData\Roaming\Godot\templates\3.6.stable\webassembly_release.zip and replace the contents of Plugins/H5 Depend on with those from the build template.



