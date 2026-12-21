# Audio (speaker icon)

The speaker icon plays a voice clip of a TAP Buddy message. Fixed messages are made ahead of time by `scripts/make_audio.py`. This page says which texts get audio and how names are spoken.

## Which texts

`scripts/audio_texts.json` lists the app text keys (`lib/l10n/app_<lang>.arb`). The list comes from the speaker icons in the mobile Figma frames (M-C03, C05, C19, C20, C24, C25, C25A, C26, C29, S-01, S-06 to S-09). It must be re-checked if Figma changes.

## The name is spoken as "Champ"

A message with only `{name}` is made as fixed audio. The voice says **"Champ"** (Hindi: **चैंप**) where the text has the child's name. The text on screen still shows the real name.

**To change the word** (for example to "friend"):
1. Edit `name_word` in `scripts/audio_texts.json`.
2. Run `python3 scripts/make_audio.py make` again, then upload `build/audio/mp3` to R2.

Every file name has a hash of the spoken text. A new word gives new hashes, so old clips are not used. Nothing in the app code needs to change.

## Texts with other placeholders

`{points}`, `{unit}`, `{correct}` and `{total}` are skipped by the script (`with_placeholders_later` in the same file). The Worker will fill them in. The Worker must build the spoken text the same way as `speak_text()` in `scripts/make_audio.py`, or the hashes will not match.

## Rules

- A language with no text of its own for a key gets no audio and no speaker icon (R-55).
- Not covered: the activity title on the task card (from the course files), the AI helper replies and the feedback text. They are dynamic.
- The API key is read from `GNANI_API_KEY` in the shell. Never write it in a file.
