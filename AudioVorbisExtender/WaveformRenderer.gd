class_name WaveformRenderer ; extends Control

var vertices:PackedVector2Array = []
var ext:AudioStreamOggEXT

var time:float = 0.0
var distance:float = 1.0

var amplitude:float = 1.0
var minimum_wave_width := 0.5
var wave_width:float = -1.0
var wave_color:Color = Color.WHITE
var bg_color:Color = Color.BLACK
var antialiasing := true
var always_render = true

enum channel {left,right}
var sample_channel:channel = channel.left



func _init(p_ext:AudioStreamOggEXT) -> void:
	clip_contents = true
	size = Vector2(100,500)
	ext = p_ext
	


func _process(_delta: float) -> void:
	if always_render: render_data()

func render_data():
	clear()
	
	if ext.pcm.is_empty(): 
		printerr('pcm is empty') 
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	
	var center = size.x / 2
	var this_channel = ['x','y'][sample_channel as int]
	#each frame is the left and right channel volume in a vector so this works
	
	for pixel in range(size.y):
		var pixel_time = time + (float(pixel) / size.y) * distance
		var sample_idx = time_to_index(pixel_time)
		if sample_idx >= ext.pcm.size(): continue
		
		var frame = ext.pcm[sample_idx] * amplitude
		var this_sample = frame[this_channel]
		
		var max_size = 0 ; var min_size = 0
		max_size = max(this_sample * center, minimum_wave_width)
		min_size = min(this_sample * center, -minimum_wave_width)
		
		var left_x_vert = center - max_size
		var right_x_vert = center - min_size
		build_line(left_x_vert,right_x_vert,pixel)
	queue_redraw()

func time_to_index(p_time: float) -> int:
	return clampi(floori(p_time * ext.sample_rate),0,ext.pcm.size())

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),bg_color)
	if vertices.is_empty(): return
	if antialiasing and wave_width < 0: wave_width = 1.0
	
	draw_polyline(vertices,wave_color,wave_width,antialiasing)

func build_line(x,xx,y):
	var line = [Vector2(x, y),Vector2(xx, y)]
	vertices.append_array(line)

func clear():
	vertices.clear()

func build():
	vertices = PackedVector2Array(vertices)
