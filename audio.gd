extends Node
var radio=0
var stations=["Off","Two Step","Grime FM","Jungle","House","Rock","Classical","London Talk"]
var engine=AudioStreamPlayer.new()
var beat=0.0
var count=0
func tone(hz,duration,loop=false,noise=0.0):
	var wave=AudioStreamWAV.new()
	wave.format=AudioStreamWAV.FORMAT_8_BITS
	wave.mix_rate=11025
	var bytes=PackedByteArray()
	var length=int(11025*duration)
	for i in length:
		var t=i/11025.0
		var v=sin(t*hz*TAU)+.28*sin(t*hz*TAU*2)+randf_range(-noise,noise)
		bytes.append(int(v*54*(1 if loop else 1.0-float(i)/length))&255)
	wave.data=bytes
	if loop:
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=length
	return wave
func _ready():
	add_child(engine)
	engine.stream=tone(70,.2,true,.24)
	if DisplayServer.get_name()!="headless": engine.play()
func beep(freq,d=.14,vol=-14,noise=.0):
	if DisplayServer.get_name()=="headless": return
	var n=AudioStreamPlayer.new()
	n.stream=tone(freq,d,false,noise)
	n.volume_db=vol
	add_child(n)
	n.finished.connect(n.queue_free)
	n.play()
func speak(line):
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH): return
	for voice in DisplayServer.tts_get_voices():
		if voice.language.replace("_","-").to_lower()=="en-gb":
			DisplayServer.tts_speak(line,voice.id,60)
			break
func tick(g,dt):
	engine.volume_db=-20 if g.p.car else -43
	engine.pitch_scale=.8+fmod(abs(g.p.speed),10)*.16
	beat-=dt
	if beat>0: return
	count+=1
	beat=15.0/[110,132,140,174,122,108,86,88][radio]
	if g.law.level and count%3==0: beep(670 if count%2 else 880,.43,-21)
	if g.sky.wet and g.room=="": beep(13,.25,-31,1)
	if g.p.car and g.p.drift>6: beep(760,.2,-24,.55)
	var channel=radio if g.p.car else (4 if g.room in ["Neon","Crown"] else 0)
	if channel==7 and count%64==0: speak("Traffic update. Delays on the south bank. This is London Talk.")
	if channel in range(1,7):
		var notes=[[0],[0,7,3,10,12,7],[0,0,3,1],[0,12,7,0,10],[0,4,7,11],[0,7,5,3],[0,4,7,12,16,12,7,4]][channel]
		if count%2==0 or channel==3: beep(110*pow(2,notes[count%notes.size()]/12.0),beat*2,-19)
		if count%4==1: beep(54,.15,-13,.12)
		if count%8==5: beep(90,.12,-21,1)
