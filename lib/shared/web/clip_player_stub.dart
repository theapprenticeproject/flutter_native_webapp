/// Plays a bundled audio file and returns a function that stops it. Outside the
/// browser there is no sound.
void Function() playClip(String assetPath, void Function() onEnded) => () {};
