class_name AudioStreamOggEXT ; extends AudioStreamOggVorbis

const bits = 16

var pcm:PackedVector2Array

var sample_rate:float:
	get():
		return packet_sequence.sampling_rate

var length:float:
	get():
		return get_length()

var channel_size:int:
	get():
		return 1 if is_monophonic() else 2

func _init(p_path:String = '') -> void:
	if p_path.is_empty(): return
	load_ogg_file(p_path)

func load_ogg_file(p_path:String): 
	var buff = load_from_file(p_path)
	if buff == null: return
	packet_sequence = buff.packet_sequence
	get_pcm()

func get_pcm():
	pcm.clear()
	var playback := instantiate_playback()
	if playback == null: return
	
	playback.start()
	while true:
		var chunk := playback.mix_audio(1,int(sample_rate)) 
		#its worth noting im pretty sure this second value doesnt matter 
		#in this case, since its just mixing the audio until it notices the chunk is empty
		if chunk.is_empty(): break
		pcm.append_array(chunk)
	playback.stop()


func time_to_index(p_time: float) -> int:
	return clampi(int(p_time * sample_rate),0,pcm.size())
