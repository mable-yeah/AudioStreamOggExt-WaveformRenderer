simple waveform renderer / ogg stream extension for godot,

to use simply



```

var ext = AudioStreamOggEXT.new(example_paths[0])

waveform = WaveformRenderer.new(ext)

```



and then call

```

waveform.time = 0.0 ; waveform.distance = 1.0

waveform.render_data()

```

or 

```

waveform.update_waveform(time,render_distance)

```

render_data() updates the waveform always when its called



while update_waveform() only updates if time or render distance changes,



it is worth noting that the higher waveform distance is the longer it takes to re-render (impacting frame rates)



be sure to check out the code comments / generated documentation.

