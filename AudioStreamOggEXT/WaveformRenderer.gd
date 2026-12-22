class_name WaveformRenderer ; extends Control


##sampled stereo channels
enum channel {left,right}

##the current AudioStreamOggExt
var ext:AudioStreamOggEXT

##the currently sampled stereo channel
var sample_channel:channel = channel.left

##time in seconds
var time:float = 0.0

##render distance in seconds
var distance:float = 1.0 

##amplitude of the current waveform
var amplitude:float = 1.0

##minimum width of the current waveform
var minimum_wave_width := 0.5

##thickness of the rendered waveform
var wave_width:float = -1.0

##wave color
var wave_color:Color = Color.WHITE

##background color
var bg_color:Color = Color.BLACK

##antialiasing
var antialiasing := false

##re-renders this waveform every frame
var always_render = false

var _vertices:PackedVector2Array


func _init(p_ext:AudioStreamOggEXT = null) -> void:
	clip_contents = true #if disabled the waveform renders beyond the control
	size = Vector2(100,500)
	ext = p_ext

##renders the current data whenever time or distance changes.
##recomended if the waveform updates through a process, 
##but time/distance doesnt change every frame
func update_waveform(p_time := time,p_distance := distance):
	if p_time == time and p_distance == distance: return
	time = p_time ; distance = p_distance
	render_data()

##renders the current data whenever called
func render_data():
	var center = size.x / 2
	_clear()
	
	if ext == null:
		_build_line(center,center,0) ; _build_line(center,center,size.y)
		return
	
	
	if sample_channel as int > ext.channel_size:
		sample_channel = ext.channel_size as channel
	
	var this_channel = ['x','y'][sample_channel as int]
	
	if ext.pcm.is_empty(): 
		printerr('pcm is empty') 
		process_mode = Node.PROCESS_MODE_DISABLED
		_build_line(center,center,0) ; _build_line(center,center,size.y)
		return
	
	for pixel in range(size.y):
		#we need range start/end so we can average out the waveform sort of
		#this makes the waveform easier to look at, especially when time is moving
		var range_start = time + (pixel / size.y) * abs(distance)
		var range_end = time + ((pixel + 1) / size.y) * abs(distance)
		
		var sample_min_start = ext.time_to_index(range_start)
		var sample_max_start = ext.time_to_index(range_end)
		
		if sample_min_start >= ext.pcm.size() || sample_min_start < 0: 
			_build_line(center,center,pixel)
			continue
		
		sample_max_start = min(sample_max_start,ext.pcm.size())
		var max_size = -INF ; var min_size = INF
		
		for sample in range(sample_min_start, sample_max_start):
			var this_sample = ext.pcm[sample][this_channel] * amplitude
			max_size = max(max_size, this_sample) 
			min_size = min(min_size, this_sample) 
		
		max_size = max(max_size * center, minimum_wave_width)
		min_size = min(min_size * center, -minimum_wave_width)
		
		var left_vert = center - max_size ; var right_vert = center - min_size
		_build_line(left_vert,right_vert,pixel)
	queue_redraw()

func _process(_delta: float) -> void:
	if always_render: update_waveform()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),bg_color)
	if _vertices.is_empty(): return
	if antialiasing and wave_width < 0: wave_width = 1.0
	draw_polyline(_vertices,wave_color,wave_width,antialiasing)

func _build_line(x,xx,y):
	var line = [Vector2(x, y),Vector2(xx, y)]
	_vertices.append_array(line)

func _clear():
	_vertices.clear()
