abstract class AudioEvent {}

class PlayIntroAudio extends AudioEvent {}

class PlayTapAudio extends AudioEvent {}

class PlayCorrectAudio extends AudioEvent {}

class PlayCorrectUpAudio extends AudioEvent {}

class PlayWrongAudio extends AudioEvent {}

class PlayEndAudio extends AudioEvent {}

class PlaySaveSuccessAudio extends AudioEvent {}

class PlaySecondTicking extends AudioEvent {}

class PlayNewTings extends AudioEvent {}

class SetAudioVolume extends AudioEvent {
  final double volume;

  SetAudioVolume({required this.volume});
}

/// Immediately stops any currently-playing audio.
class StopAllAudio extends AudioEvent {}

class PlayCustomAudio extends AudioEvent {
  final String asset;
  final String? package;

  PlayCustomAudio({required this.asset, this.package});
}

/// Starts (or, if already the current track, no-ops) a looping background
/// music track. Runs on its own player, independent of one-shot SFX.
class PlayMusic extends AudioEvent {
  final String asset;
  final String? package;

  PlayMusic({required this.asset, this.package});
}

class PauseMusic extends AudioEvent {}

class ResumeMusic extends AudioEvent {}

/// Stops and disposes the background-music player.
class StopMusic extends AudioEvent {}
