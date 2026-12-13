# Evidence Template

Copy this file to `docs/evidence/desktop/<task-id>.md` and fill it in. Replace
`<...>` placeholders. Never claim something you did not run.

```markdown
# <Task ID> — <Task title>

- Date: YYYY-MM-DD HH:MM IST
- Agent/model: <name>
- Branch: feat/desktop
- Commit: <hash>
- Status: PASS / FAIL / BLOCKED

## Environment

- OS: Ubuntu <version> / Windows <version>
- Flutter: 3.47.5 · Dart: 3.13.4
- Display: Wayland / X11 / Xvfb <size>
- Window sizes tested: <list>
- Text scales tested: <list>
- Themes tested: <list>

## What changed

<Short factual summary. Files and behaviour.>

## Commands and results

| Command | Result |
|---|---|
| `dart format --set-exit-if-changed .` | <0 changed> |
| `flutter analyze` | <No issues found!> |
| `flutter test` | <N/N passed> |
| `bash tool/docs_check.sh` | <PASSED with 0 warnings> |
| `flutter build linux --debug` | <built> |
| <other> | <result> |

## Screenshots

| Path | What it shows |
|---|---|
| `docs/evidence/desktop/<file>.png` | <description> |

## Mobile regression

- [ ] Existing widget tests pass
- [ ] Overflow tests pass at 320 px / 200 %
- [ ] Android debug build (if dependencies or shared code changed)

## Desktop verification

- [ ] 900×600 / 1024×700 / 1280×800 / 1440×900 / 1920×1080
- [ ] Text scale 1.0 / 1.3 / 2.0
- [ ] Light / dark (and AMOLED if theme changed)
- [ ] Keyboard path
- [ ] Mouse path
- [ ] Empty / loading / error states

## Known limitations / follow-ups

- <none or list>

## Reviewer note

<Optional second-pass check. What was checked, what was not.>
```

## Rules

- Store screenshots under `docs/evidence/desktop/`, compressed, named
  `<task-id>-<description>.png`.
- Do not include personal customer data, phone numbers or payment details in
  screenshots. Use demo/anonymised data.
- If a screenshot came from Xvfb, say so.
- If a platform was not tested, write “not verified” and why.
