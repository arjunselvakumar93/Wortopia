extends Control

var kind = 0
var ink = Color("2e6254")

func _draw() -> void:
	var w = 3.0
	match kind:
		0: # headphones
			draw_arc(Vector2(28,27),20,PI,TAU,24,ink,w,true)
			draw_style_box(style(),Rect2(6,23,10,23))
			draw_style_box(style(),Rect2(40,23,10,23))
		1: # open book
			draw_polyline(PackedVector2Array([Vector2(28,46),Vector2(6,41),Vector2(6,8),Vector2(28,13),Vector2(50,8),Vector2(50,41),Vector2(28,46),Vector2(28,13)]),ink,w,true)
			for y in [22,30]:
				draw_line(Vector2(13,y),Vector2(22,y+2),ink,2,true)
				draw_line(Vector2(34,y+2),Vector2(43,y),ink,2,true)
		2: # pencil and page
			draw_polyline(PackedVector2Array([Vector2(45,34),Vector2(45,49),Vector2(7,49),Vector2(7,8),Vector2(27,8)]),ink,w,true)
			draw_polyline(PackedVector2Array([Vector2(23,36),Vector2(27,24),Vector2(45,6),Vector2(52,13),Vector2(34,31),Vector2(23,36)]),ink,w,true)
		3: # chat
			draw_style_box(style(),Rect2(5,6,47,34))
			draw_polyline(PackedVector2Array([Vector2(16,39),Vector2(16,50),Vector2(29,40)]),ink,w,true)
			for x in [17,28,39]: draw_circle(Vector2(x,23),2,ink)
		4: # home
			draw_polyline(PackedVector2Array([Vector2(3,25),Vector2(28,5),Vector2(53,25)]),ink,w,true)
			draw_polyline(PackedVector2Array([Vector2(10,21),Vector2(10,49),Vector2(46,49),Vector2(46,21)]),ink,w,true)
			draw_rect(Rect2(24,31,10,18),ink,false,w)
		5: # dice
			draw_style_box(style(),Rect2(7,6,44,44))
			for p in [Vector2(18,17),Vector2(40,17),Vector2(29,28),Vector2(18,39),Vector2(40,39)]: draw_circle(p,3,ink)
		6: # apartment key
			draw_arc(Vector2(17,17),11,0,TAU,24,ink,4,true)
			draw_line(Vector2(25,25),Vector2(49,49),ink,5,true)
			draw_line(Vector2(40,40),Vector2(45,34),ink,4,true)
			draw_line(Vector2(46,46),Vector2(52,40),ink,4,true)
		7: # suitcase
			draw_style_box(style(),Rect2(5,15,48,35))
			draw_polyline(PackedVector2Array([Vector2(20,15),Vector2(20,6),Vector2(37,6),Vector2(37,15)]),ink,w,true)
			for x in [17,41]: draw_line(Vector2(x,17),Vector2(x,48),ink,2,true)
		8: # bread roll
			draw_arc(Vector2(29,31),23,PI,TAU,24,ink,w,true)
			draw_line(Vector2(6,31),Vector2(9,43),ink,w,true)
			draw_line(Vector2(9,43),Vector2(49,43),ink,w,true)
			draw_line(Vector2(49,43),Vector2(52,31),ink,w,true)
			for x in [20,30,40]: draw_line(Vector2(x,14),Vector2(x-5,25),ink,w,true)

func style() -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = Color.TRANSPARENT
	s.border_color = ink
	s.set_border_width_all(3)
	s.set_corner_radius_all(5)
	return s
