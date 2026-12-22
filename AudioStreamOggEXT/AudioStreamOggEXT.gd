class_name AudioStreamOggEXT ; extends AudioStreamOggVorbis

##stored pcm of the current stream
var pcm:PackedVector2Array

##sample rate
var sample_rate:float:
	get():
		return packet_sequence.sampling_rate

##length of the current stream, in seconds
var length:float:
	get():
		return get_length()

##size of the current sample's stereo channels
var channel_size:int:
	get():
		return 1 if is_monophonic() else 2

var _mix_rate:float:
	get():
		return AudioServer.get_mix_rate()

func _init(p_path:String = '') -> void:
	if p_path.is_empty(): return
	load_ogg_file(p_path)

##sets the pcm of this stream
func get_pcm():
	pcm.clear()
	var playback := instantiate_playback()
	if playback == null: return
	
	playback.start()
	while true:
		var chunk := playback.mix_audio(1,int(sample_rate)) 
		#its worth noting im pretty sure this second value doesnt matter in this case, 
		#since its just gathering frames until it notices the chunk is empty
		if chunk.is_empty(): break
		pcm.append_array(chunk)
	playback.stop()


##returns the index of the pcm at "time"
func time_to_index(p_time: float) -> int:
	return clampi(int(p_time * _mix_rate),0,pcm.size())

##loads the given path into this stream and gets the pcm
func load_ogg_file(p_path:String): 
	var buff = load_from_file(p_path)
	if buff == null: return
	packet_sequence = buff.packet_sequence
	get_pcm()

##sets the packet sequence and gets the pcm from an existing stream
func load_from_existing(p_stream:AudioStreamOggVorbis):
	if p_stream == null: return
	packet_sequence = p_stream.packet_sequence
	get_pcm()

##assigns the result from get_as_buffer to this stream
func assign_from_buffer(p_buffer:Dictionary) -> void:
	packet_sequence = p_buffer.packet ; pcm = p_buffer.pcm

##returns the packet sequence and pcm as a buffer
func get_as_buffer() -> Dictionary:
	return {'packet':packet_sequence.duplicate(),'pcm':pcm.duplicate()}
