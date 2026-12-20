class_name AudioStreamOggEXT ; extends AudioStreamOggVorbis

var pcm:PackedVector2Array

var sample_rate:float:
	get():
		return packet_sequence.sampling_rate

var length:float:
	get():
		return get_length()

func _init(p_path:String) -> void:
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
		var chunk := playback.mix_audio(1,9999)
		if chunk.is_empty(): break
		pcm.append_array(chunk)
	playback.stop()
