extends RefCounted
static func rect(point: Vector2, size: Vector2, pivot: Vector2 = Vector2(0.5,0.9)) -> Rect2:
	return Rect2(Vector2(point.x,point.y*0.57)-size*pivot,size)
static func overlaps(a: Vector2, a_size: Vector2, b: Vector2, b_size: Vector2, margin: float = 3.0) -> bool:
	return rect(a,a_size).grow(margin).intersects(rect(b,b_size))
