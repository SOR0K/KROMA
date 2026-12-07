extends Node2D
# 바닥 타일 (한 장짜리 그림으로 · 타일마다 네모를 그리지 않아요 · 성능)
var m

func _draw() -> void:
	if m != null:
		m._ground_tiles(self)
