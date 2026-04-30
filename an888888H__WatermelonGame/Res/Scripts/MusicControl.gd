extends Node

var bg_music

func _ready():
	if (!GameSetting.bg_music_enable): return

	bg_music = self.get_node("AudioStreamPlayer2D")
	var audio_stream = ResourceManager.load_audio("bg_music", GameSetting.bg_music)
	if (GameSetting.bg_music_type == FileUtility._audio_type.mp3):
		audio_stream.loop = true
	elif (GameSetting.bg_music_type == FileUtility._audio_type.wav):
		audio_stream.loop_mode = AudioStreamSample.LOOP_BACKWARD
	
	bg_music.stream = audio_stream
	bg_music.play()
