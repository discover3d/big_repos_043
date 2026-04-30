extends Panel

var login_panel
var register_panel

func _ready():
	login_panel = self.get_node("Login")
	init_login()
	register_panel = self.get_node("Register")
	init_register()

func init_login():
	login_panel.get_node("Confirm").connect("button_down", self, "on_login")
	login_panel.get_node("Cancel").connect("button_down", self, "on_cancel_login")
	login_panel.get_node("Register").connect("button_down", self, "on_open_register_panel")

func on_login():
	self.queue_free()
func on_cancel_login():
	self.queue_free()
func on_open_register_panel():
	login_panel.visible = false
	register_panel.visible = true

func init_register():
	register_panel.get_node("Confirm").connect("button_down", self, "on_register")
	register_panel.get_node("Cancel").connect("button_down", self, "on_cancel_register")
	
func on_register():
	register_panel.visible = false
	login_panel.visible = true
func on_cancel_register():
	register_panel.visible = false
	login_panel.visible = true
	
