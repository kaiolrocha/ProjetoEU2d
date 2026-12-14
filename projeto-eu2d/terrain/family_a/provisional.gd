extends RefCounted

const OVERLAP := 4.0
const COLOR := Color("342c1f")


static func area(box: Rect2, depth: float, interior: Rect2) -> Rect2:
	if depth >= box.size.y:
		return Rect2()
	var top := maxf(0.0, depth - OVERLAP)
	return Rect2(box.position + Vector2(0, top), Vector2(box.size.x, box.size.y-top)).intersection(interior)
