class_name PropData
extends Resource
## One kind of street decoration (tree, bench, bush...): its picture and the
## ground footprint that blocks walking and snowballs. The picture is drawn
## with its bottom-centre on the prop's position (the feet / ground point).

@export var texture: Texture2D
## Collision rectangle on the ground, in pixels. It sits on the position and
## extends upward, so only the trunk or base blocks, not the whole picture.
@export var footprint: Vector2 = Vector2(14.0, 8.0)
