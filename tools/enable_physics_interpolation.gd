@tool
extends EditorScript
## ONE-SHOT: turns on 2D physics interpolation in project.godot.
## Run with this script open: File > Run (Ctrl+Shift+X). Delete after.
## Then close and reopen the project (settings are read at startup).


func _run() -> void:
	ProjectSettings.set_setting("physics/common/physics_interpolation", true)
	print("save: ", error_string(ProjectSettings.save()))
