extends Node
const RATE = 16000
var samples = {}
var loops = {}
var settings
var falling = false
var rng = RandomNumberGenerator.new()

func setup(stats):
	settings = stats
	if DisplayServer.get_name()=="headless": return
	rng.seed = 314159
	var lengths = {"step":0.18,"metal":0.43,"paper":0.51,"hit":0.34,"wood":0.47,"cry":1.3,"wind":2,"room":6,"music":12}
	for k in lengths:
		samples[k] = synth(k,lengths[k])
		if k in ["room","music","wind"]:
			var p = AudioStreamPlayer.new()
			add_child(p)
			p.stream = samples[k]
			loops[k] = p
			p.play()
	refresh()

func synth(k,seconds):
	var stream = AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var data = PackedByteArray()
	var n = int(seconds*RATE)
	data.resize(n*2)
	var low = 0.0
	var pop = 0.0
	for i in n:
		var t = float(i)/RATE
		var a = t*TAU
		var noise = rng.randf_range(-1,1)
		low = lerp(low,noise,0.072)
		var v = 0.0
		match k:
			"step","hit":
				v = (sin(a*(106-110*t))*0.63+low+noise*0.18)*exp(-t*15)
				if k=="step": v = v*0.47+sin(a*1480)*0.08*exp(-t*28)
			"metal": v = (sin(a*1230)+sin(a*1712)+noise)*0.21*exp(-fmod(t,0.112)*28)*exp(-4*t)
			"paper": v = (noise-low)*0.19*(0.6+sin(a*8)*0.4)
			"wood": v = (noise+sin(a*243)*0.52)*exp(-fmod(t,0.068)*53)*exp(-t*5)
			"cry": v = sin(a*(510-88*t)+2*sin(a*6))*0.22*sin(PI*t/seconds)
			"wind": v = low*0.7+sin(67*a)*0.07+noise*0.04*(1+sin(5*a))+0.037*sin(79*a+sin(11*a)*3)
			"room":
				if noise>0.998: pop = 0.32
				pop*=0.97
				var drop = fmod(t,2)
				v = noise*pop+low*0.25+sin(a*48)*0.045+sin(TAU*drop*(990-640*drop))*exp(-drop*18)*0.12
			"music":
				var note = [146.83,110,130.81,98,110,87.31][int(t/2)]
				v = (sin(a*55)+sin(a*82.5))*0.12+sin(a*note)*0.19*sin(PI*fmod(t,2)/2)
		v*=min(1.0,min(t,seconds-t)*80)
		data.encode_s16(i*2,int(clamp(v,-1,1)*32000))
	stream.data = data
	if seconds>=2:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = n
	return stream

func refresh():
	for k in loops:
		var volume = settings.music if k=="music" else settings.sound
		if k=="wind" and not falling: volume=0
		loops[k].volume_db = linear_to_db(max(volume*0.58,0.00001))

func wind(on):
	if falling!=on:
		falling = on
		refresh()

func play(k,gain=1.0):
	if samples.is_empty() or settings.sound<=0: return
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = samples[k]
	p.volume_db = linear_to_db(settings.sound*gain*0.74)
	p.pitch_scale = randf_range(0.82,1.12)
	p.finished.connect(p.queue_free)
	p.play()
