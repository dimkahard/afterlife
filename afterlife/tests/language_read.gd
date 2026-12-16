extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var settings = root.get_node("Settings")
	assert(settings.language == "ru")
	assert(not settings.blood_enabled)
	assert(settings.l("Resume", "Продолжить") == "Продолжить")
	print("PASS language and blood setting survive a separate process")
	quit()
