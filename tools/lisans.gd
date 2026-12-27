extends SceneTree

func _init():
	var output = FileAccess.open("res://assets/Godot.txt",FileAccess.WRITE)
	output.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		output.store_line(component.name)
		for item in component.parts:
			output.store_line(", ".join(item.files))
			output.store_line("\n".join(item.copyright))
			output.store_line(item.license+"\n")
	var licenses = Engine.get_license_info()
	for key in licenses:
		output.store_line(key+"\n"+licenses[key])
	output.close()
	quit()
