class_name StoryData
extends Resource
## A whole story (intro, ending...): its pages in order and the scene that
## follows when the last page is done.

@export var pages: Array[StoryPage] = []
@export_file("*.tscn") var next_scene: String
