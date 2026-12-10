# Requests for the backend developer (copy update, Dec 2026)

Written 2026-12-07 after the product team sent the revised copy ("App V1& V1.1 Copy"). Simple list: what is needed, why, and what the app does today. No secrets or real student data in this file.

## 1. Texts that the backend sends (please update)

The app owns almost all texts. These two come from the Worker or Frappe, so only you can change them.

| Sheet ID | Where the student sees it | New English from the product team |
|---|---|---|
| TXT-0071 | Chat, after the feedback is given (M-C24) | Amazing job on this activity! Your work is outstanding. Keep it up! |
| TXT-0094 | Chat, work was the wrong kind (M-C25A) | *Oh no `<username>`!!!*💔 ⏎ This isn't the right kind of work for this activity 🥺 ⏎ You'll get 25 points only when you send your work as a photo or video 📷 ⏎ I know you'll do better next time 💪 |

Notes:
- `⏎` means a new line. `<username>` is replaced by the first name.
- TXT-0094: today the app builds this message from the feedback text of the Worker. Please tell us if the Worker sends the whole text or only a reason, so we do not show it twice.
- The product team's Hindi for both texts is in the sheet.

## 2. API changes we need

### Needed for the new copy
1. **Masked phone number (Edit profile).** The product team wants the first and last 2 digits visible (tracker issue 8). Please send a ready masked value in the profile answer, for example `phone_masked`: `98••••••21`. The app must never get the full number. Today the app shows no number, because the Worker does not send it.
2. **Update profile.** The Edit profile page has name and surname fields, but the app cannot save them (tracker issue 9). The Update button is disabled until there is a call to change the name. Please say which fields the student may change.
3. **Class value for the new-year welcome.** New text (TXT-0113): "Welcome back, Aarav! ⏎ You're now in Class 6! Let's see what's new." The app needs the student's current class and a way to know that the class changed since the last visit (for example `grade` plus `grade_changed: true` in `/progress/sync` or the profile). `/profile/get_profile` already has `grade`; please confirm it is the current class.

### Already asked before, still open
4. **`/progress/sync` answered `{"changed":false,"updated_at":0}` for a student who has progress.** Please check. The app reads `updated_at: 0` as "a reset account" and forgets what it saved on the phone. Then Home shows "Start Activity", and the quiz can be taken again (the Worker then answers 409 `quiz_has_already_been_graded_for_this_unit`). Also `/progress/sync` answered 429 at least once.
5. **Which steps are done** (`unit_progress`: `video_watched`, `quiz_graded`, `submission_sent`, `submission_valid`) in `sync` and the login answers.
6. **`points_awarded` in each `submission/list` row.** A valid work came with 0 points, so the Me page shows the rule value as a stand-in.
7. **Points for each quiz answer.** The Figma toast shows "+15 points". Today the Worker gives the quiz points once at the end, so the toast has no number.
8. **A code for a failed review.** `status: Failed` today makes the child wait. A bad upload and a problem in the review service need different codes.
9. **Name fixes in the test Worker:** `point_tiers` (contract) against `tiers` (test Worker), `submission_id` against `name`, and a `score` field in `last_submission` of `/progress/sync`.
10. **`CONFLICT` on `submit_artwork`.** Please add a `sub_code` for "same work sent before" and for "same photo sent twice", like the quiz already has. The app can then say the right thing.

### Later versions (no hurry)
11. Class-code sign-in for a shared computer (the "SL" screens) and the events / Builder Festival texts. They are listed in `texts-not-in-app.md`.
12. Video length per unit, if the product team wants the "2:00" badge on the video card.
