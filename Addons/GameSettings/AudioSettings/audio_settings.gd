class_name AudioSettings
## Object class meant to be created as an object for the audio settings as a
## part of a global autoload.

## Value of the settings for master audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var master_audio : int = 50:
	set(new_master_audio):
		master_audio = clampi(new_master_audio, 0, 100)

## Value of the settings for sound effects audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var sfx_audio : int = 50:
	set(new_sfx_audio):
		sfx_audio = clampi(new_sfx_audio, 0, 100)

## Value of the settings for music audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var music_audio : int = 50:
	set(new_music_audio):
		music_audio = clampi(new_music_audio, 0, 100)

## Value of the settings for ambience related audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var ambient_audio : int = 50:
	set(new_ambient_audio):
		ambient_audio = clampi(new_ambient_audio, 0, 100)

## Value of the settings for voice/dialogue audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var voice_audio : int = 50:
	set(new_voice_audio):
		voice_audio = clampi(new_voice_audio, 0, 100)

## Value of the settings for user interface audio as a whole number percentage. [br]
## This value is automatically clamped from (0 - 100) as an integer.
var ui_audio : int = 50:
	set(new_ui_audio):
		ui_audio = clampi(new_ui_audio, 0, 100)


## Getter for [member master_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_master_audio() -> int:
	return master_audio


## Setter for [member master_audio] set with [param new_master_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_master_audio(new_master_audio : int) -> void:
	master_audio = new_master_audio


## Getter for [member sfx_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_sfx_audio() -> int:
	return sfx_audio


## Setter for [member sfx_audio] set with [param new_sfx_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_sfx_audio(new_sfx_audio : int) -> void:
	sfx_audio = new_sfx_audio


## Getter for [member music_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_music_audio() -> int:
	return music_audio


## Setter for [member music_audio] set with [param new_music_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_music_audio(new_music_audio : int) -> void:
	music_audio = new_music_audio


## Getter for [member ambient_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_ambient_audio() -> int:
	return ambient_audio


## Setter for [member ambient_audio] set with [param new_ambient_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_ambient_audio(new_ambient_audio : int) -> void:
	ambient_audio = new_ambient_audio


## Getter for [member voice_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_voice_audio() -> int:
	return ambient_audio


## Setter for [member voice_audio] set with [param new_voice_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_voice_audio(new_voice_audio : int) -> void:
	voice_audio = new_voice_audio


## Getter for [member voice_audio]. [br]
## When used from an global autoload, standard practice is to access from
## a getter instead of direct paramter access.
func get_ui_audio() -> int:
	return ambient_audio


## Setter for [member ui_audio] set with [param new_ui_audio]. [br]
## When used from an global autoload, standard practice is to set from
## a setter instead of direct paramter access.
func set_ui_audio(new_ui_audio : int) -> void:
	ui_audio = new_ui_audio
