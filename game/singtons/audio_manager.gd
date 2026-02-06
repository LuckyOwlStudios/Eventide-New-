extends Node

const WARP_DRIVE_SPOOLING = preload("uid://dgh1xjigrnbtu")

enum BUS {
	MASTER,
	MUSIC,
	RAYTRACED_AMBIENT,
	RAYTRACED_REVERB
}

var bus_dict: Dictionary[BUS, String] = {
	BUS.MASTER: "Master",
	BUS.MUSIC: "Music",
	BUS.RAYTRACED_AMBIENT: "RaytracedAmbient",
	BUS.RAYTRACED_REVERB: "RaytracedReverb"
}

func play_sound(audio_stream: AudioStream, bus: BUS = BUS.MASTER, volume: float = 1, pitch: float = 1):
	var new_audio: AudioStreamPlayer = AudioStreamPlayer.new()
	new_audio.stream = audio_stream
	new_audio.bus = bus_dict.get(bus, BUS.MASTER)
	new_audio.volume_db = volume - 1
	new_audio.pitch_scale = pitch
	get_tree().get_root().add_child(new_audio)
	new_audio.finished.connect(func(): new_audio.queue_free())
	new_audio.play()

func play_raytraced_sound(audio_stream: AudioStream, location: Vector3 = Vector3.ZERO, bus: BUS = BUS.RAYTRACED_AMBIENT, volume: float = 1, pitch: float = 1):
	var new_audio: RaytracedAudioPlayer3D = RaytracedAudioPlayer3D.new()
	new_audio.stream = audio_stream
	new_audio.bus = bus_dict.get(bus, BUS.MASTER)
	new_audio.volume_db = volume - 1
	new_audio.pitch_scale = pitch
	get_tree().get_root().add_child(new_audio)
	new_audio.position = location
	new_audio.finished.connect(func(): new_audio.queue_free())
	new_audio.play()
