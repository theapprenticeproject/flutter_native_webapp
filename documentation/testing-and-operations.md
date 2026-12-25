# Testing and Operations

## Automated tests

```bash
flutter test
flutter analyze
npm run format:check
mkdocs build --strict
```

Current Flutter tests cover onboarding flow parsing, classroom stage resolution, learner/course submission index separation, local progress restoration, archetype step selection, and that the old weekly limit fields are ignored. Error tests check that every failure becomes a plain message with a button that can fix the cause (R-44), and that no screen prints a raw error. Guard tests fail if removed features (the AI review, the TapBuddy chat, the weekly cap, streaks, gems and the archetype calculation) come back into `lib/`.

Widget tests use the real Inter font. `test/flutter_test_config.dart` loads the bundled files from `assets/google_fonts/` before every test file. Without it, Flutter draws text with a wide square font (for example "Ask TAP" is 144 wide, and 96 with Inter), so a layout that overflows in a test can fit on a phone, and the other way round.

Add tests when changing cache behavior, progress indexes, flow JSON parsing, or API response models.

### Browser test of the saved sign-in

`test/web_only/secure_storage_web_test.dart` runs in a real browser, with the real web secure storage. It shows why the sign-in values are written one after another: on the web, the first write makes the encryption key, so writes done at the same time make several keys, and only one is kept. The other values then cannot be read (`OperationError`), and every request fails. The store also treats an unreadable value as missing and clears the broken storage, so the student can open a new link. Run it with:

```bash
flutter test --platform chrome test/web_only
```
(It needs Chrome or Edge. Set `CHROME_EXECUTABLE` if it is not found. The normal `flutter test` skips it.)

### Getting a login link from the test Worker

`POST /test/mint-link` makes a link for a seeded phone. The test Worker **renamed the key**: the code is in `data.magic_link` (it was `data.code`). Use `magic_link`, and the old name only as a fallback:

```bash
code=$(curl -s -X POST https://tapapp-test-worker.tapific.workers.dev/test/mint-link \
  -H 'Content-Type: application/json' -d '{"phone":"919100000001"}' \
  | python3 -c 'import sys,json;d=json.load(sys.stdin)["data"];print(d.get("magic_link") or d.get("code"))')
echo "http://localhost:8080/#/l/$code"
```

**Serve the build with `scripts/serve_web.py`, not with `python3 -m http.server`.** The WhatsApp link is `https://<app-host>/<code>`, a path with no file behind it. Firebase hosting sends such a path to `index.html` (the rewrite in `firebase.json`). The plain Python server answers 404. `python3 scripts/serve_web.py` (port 8080, folder `build/web`) does the same rewrite, so `http://localhost:8080/<code>` opens like the real link. The Worker must allow the origin `http://localhost:8080` (CORS).

### Testing the photo upload against the test Worker

The test Worker's upload address is fake, so a real upload always fails there. Build with `SKIP_UPLOAD=1` to skip only the file upload. The slot request and `submit_artwork` still run for real:

```bash
SKIP_UPLOAD=1 WORKER_URL=https://tapapp-test-worker.tapific.workers.dev scripts/build_web.sh
```
The script refuses `SKIP_UPLOAD=1` with no `WORKER_URL`, or with the production Worker. Never deploy a build made with it.

### Live test against the test Worker

`test/live/test_worker_login_live_test.dart` signs in against the real test Worker with its seeded phones: one student, three siblings, a lost student token, and a bad code. It only reads and signs in. It never writes progress. It is skipped unless you give the Worker address:

```bash
flutter test test/live --dart-define=WORKER_URL=https://tapapp-test-worker.tapific.workers.dev
```

The test Worker's data is shared by everyone who tests, so numbers such as points can change between runs. The test avoids checking them.

## Manual critical-path test

1. Login and select a learner profile.
2. Confirm Home displays the correct next unit and thumbnail.
3. Complete video, submission, and quiz; verify one final progress request.
4. Confirm XP and enrollment indexes increase once.
5. Choose **Maybe later** and return Home.
6. Reopen Class and verify the next unit does not start automatically.
7. Choose **Let's go** and complete the second unit.
8. Complete a third unit and confirm nothing blocks it (v1 has no weekly limit, R-39).
9. Restart during a unit and confirm local stage recovery.
10. Test phone and desktop widths.

## Inspecting and repairing dev test learners

The file `scripts/frappe/dev_learner_tools.py` helps when a test account shows the wrong course, or when it must run onboarding again. Use it on the **dev** Frappe site only. Copy the file to the server. Then, in the bench folder, run:

```bash
bench --site <site-name> console
```
```python
exec(open("/path/to/dev_learner_tools.py").read())
show_phone("9123456780")                      # profiles, learners, enrollments (read only)
set_course("TL00017435", "Basic-Electronics-science-lab-C2258")              # dry run
set_course("TL00017435", "Basic-Electronics-science-lab-C2258", apply=True)  # saves
reset_for_onboarding("9123456780", "TL00017435", apply=True)  # run onboarding again
```

- Every function prints the site name first. Check it before you change anything.
- A function that writes only shows what it would change, until you add `apply=True`.
- `set_course(..., ignore_links=True)` skips the Frappe check that the course exists in the linked list. On the dev site, working enrollments store the app's course ids (like `Basic-Electronics-science-lab-C2258`). Frappe may refuse to save such a value without this option.
- After a change, log out and log in again, or use a private window. The app reads saved learner data first.
- `show_schema()` and `course_names()` show the doctypes and fields that the script needs. Use them if the backend changes.

## Rate limits

Worker limits are per Cloudflare client IP:

| Bucket                     | Limit         |
| -------------------------- | ------------- |
| Forgot-password OTP        | 5 per hour    |
| Tapbuddy/submission review | 20 per hour   |
| Other routes               | 60 per minute |

If KV is unavailable or errors, the current Worker fails open. Monitor KV errors because rate limiting is then inactive.

## Troubleshooting

### Asset returns 404

Confirm exact file case, `pubspec.yaml` declaration, and perform a full rebuild. Browser `/assets/assets/...` paths are expected for logical paths beginning with `assets/`.

### Learner state never changes

Inspect `/learner/submit-progress` for `progress_recorded`, `conflict`, and enrollment indexes. Confirm deployed Frappe implements the method targeted by the Worker.

### Wrong unit opens

Compare enrollment `videos_completed`, `submission_index`, and `quizzes_completed`. The current unit is the first unit whose required components are incomplete. Do not substitute the learner-wide submission index.

### Next unit starts after Maybe later

Inspect the cached Home continuation marker. It must be cleared only by **Let's go**, not when Class opens or **Maybe later** is selected.

### Protected endpoint returns 401

Check bearer format, token type, phone ownership, expiry, and whether Worker/Frappe JWT secrets match. A token returned in a successful response is a refresh and should replace the old token.

## Production signals

Monitor Worker request count, `401`, `429`, and `5xx` rates; Frappe method latency and job failures; progress conflicts; and frontend asset errors. Never log passwords, OTPs, bearer tokens, full student submissions, or secret values.
