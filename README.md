# Sign Language Translator

<div align="center">

**Real-time Saudi Sign Language → Arabic / English text + speech, from a webcam or phone camera.**

Reads one- and two-handed signs from the camera, recognises **50 words** from the official
dictionary of the Saudi Association for Hearing Impairment ([sshi.sa](https://sshi.sa)),
shows each word as Arabic or English text, and speaks it aloud. It runs three ways:
a desktop chat app (Python + Flutter), a terminal live translator, and a standalone
phone-browser app — all on-device, nothing is sent to a server.

[Features](#features) · [Install](#installation) · [Run it](#run-it) · [Train / record](#training-and-recording-your-own-signs) · [Project structure](#project-structure) · [Troubleshooting](#troubleshooting)

</div>

![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![MediaPipe](https://img.shields.io/badge/MediaPipe-1.0.1-00C853)
![TensorFlow](https://img.shields.io/badge/TensorFlow-2.21.0-FF6F00?logo=tensorflow&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

> **Maintainer:** [Chandan](https://github.com/chandanthapa-07) ·
> Repository: [chandanthapa-07/sign-language-translator-main](https://github.com/chandanthapa-07/sign-language-translator-main)

```mermaid
flowchart LR
    A[Camera] --> B[MediaPipe: hands + shoulders]
    B --> C[Body-relative features<br/>30 frames × 128]
    C --> D[3 LSTM models, averaged<br/>last 2 s]
    D --> E[Timing rules: hold 0.75 s]
    E --> F[Arabic / English text + speech]
```

## Features

- **50 signs** (51 model labels incl. `nothing`): greetings, health, family, places,
  time and linking words — `hello, thank_you, yes, no, help, water, sorry, doctor,
  hospital, father, mother, school, today, tomorrow, …` (full list in
  [`labels_translation.json`](labels_translation.json) / [`model/labels.json`](model/labels.json)).
- **Bilingual UI** — **English** (default), Hindi, Nepali or Arabic (RTL), light/dark mode, spoken output in the
  on-screen language with English fallback (`flutter_app/` + `phone_app/`). Theme colour: **blue** (`#2563EB`).
- **Three runtimes, one model:**
  1. **Desktop chat app** — `app.py` (FastAPI + WebSockets) runs the camera/model and
     serves the Flutter screen at <http://127.0.0.1:8000>: live camera with skeleton,
     sentence + history, on-screen hints (move closer/back/centre), camera on/off,
     mute, and a built-in **accuracy test** (50 signs × 2 rounds).
  2. **Terminal translator** — `predict_live.py`: camera overlay, top-3 predictions,
     words printed in English + Arabic; also `--video` headless testing on files.
  3. **Phone app** — `phone_app/`: the whole pipeline (MediaPipe Web + the LSTM in
     plain JavaScript) in the phone browser, installable to the home screen (PWA),
     works offline after first load, no computer/server needed.
- **Body-relative features:** landmarks are measured from the shoulder midpoint and
  divided by shoulder width, so recognition is distance/aspect-ratio independent.
- **Pretrained model included** — `model/gesture_lstm.keras` (3 averaged LSTMs) plus
  MediaPipe's `hand_landmarker.task` / `pose_landmarker_lite.task` are in the repo,
  so the app runs immediately without training.
- **Session logging:** every run writes decisions to `logs/session-<date>-<time>.csv`
  and accuracy-test results to `logs/test-<date>-<time>.json` for review/replay.

### Reported results (original signer/data)

| What | Result |
|---|---|
| Signer's unseen recordings | 83% correct (233/280, 14 recorded words) |
| Dictionary videos through live rules | 50/53 words found, no wrong words |
| Phone app vs Python model | within 0.0000002 on 20 clips; 15/15 dictionary videos |
| Strongest words | help, no, sorry, yes, bathroom, hungry, water (≥90%) |
| Weakest words | fine (35%), medicine (60%), hello (65%) — look-alike signs |

Recordings originally came from one signer, so other signers may score lower —
record your own samples (below) to adapt the model to you.

## Installation

### Prerequisites

| Tool | Version | Notes |
|---|---|---|
| Python | **3.12** (pinned deps target 3.12) | `python3 --version` |
| Git | any recent | to clone |
| Webcam | — | built-in or USB; a phone can use `phone_app/` instead |
| Flutter | 3.x, Dart `^3.13.3` (`flutter_app/pubspec.yaml`) | only needed for the desktop Flutter screen (`app.py`); `predict_live.py` and `phone_app/` do not need it |
| Python venv tooling | Debian/Ubuntu: `python3-venv` / `python3.12-venv` | or `pip install virtualenv` (used if `apt` is unavailable) |

### Linux / macOS

```bash
git clone https://github.com/chandanthapa-07/sign-language-translator-main.git
cd sign-language-translator-main

# 1) Python environment (3.12)
python3 -m venv .venv            # if this fails with "ensurepip is not available":
# sudo apt install python3.12-venv   # Debian/Ubuntu
# …or:  virtualenv .venv -p python3.12
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# 2) Flutter screen (skip if you only use predict_live.py / phone_app/)
export PATH="$HOME/flutter/bin:$PATH"   # adjust to wherever Flutter is installed
cd flutter_app
flutter pub get
flutter build web --no-tree-shake-icons
cd ..
```

### Windows (PowerShell)

```powershell
git clone https://github.com/chandanthapa-07/sign-language-translator-main.git
cd sign-language-translator-main
py -3.12 -m venv .venv
$py = ".\.venv\Scripts\python.exe"
& $py -m pip install --upgrade pip
& $py -m pip install -r requirements.txt

cd flutter_app
flutter pub get
flutter build web --no-tree-shake-icons
cd ..
# In every new terminal:  $py = ".\.venv\Scripts\python.exe"
```

### Dependencies (all of them)

**Python — [`requirements.txt`](requirements.txt)** (installed into `.venv` above):

| Package | Constraint | Used for |
|---|---|---|
| `mediapipe` | `==1.0.1` (pinned — 1.0 removed the old `mp.solutions` API) | hand/pose tracking (`landmarks.py`, new Tasks API) |
| `opencv-contrib-python` | `>=5.0` | camera/video, drawing — ⚠️ do **not** also install `opencv-python` (they overwrite each other's `cv2`) |
| `numpy` | `>=2.0` | features/arrays |
| `scikit-learn` | `>=1.5` | static-gesture random forest (`train_model.py`) |
| `tensorflow` | `==2.21.0` (pinned to the version verified with mediapipe 1.0.1) | LSTM training/inference |
| `fastapi` | `>=0.115` | `app.py` server (+ `pydantic`, pulled in automatically) |
| `uvicorn` | `>=0.30` | ASGI server for `app.py` |
| `websockets` | `>=13` | `/ws`, `/ws/video` streaming |

**Flutter — [`flutter_app/pubspec.yaml`](flutter_app/pubspec.yaml)** (`flutter pub get`):

`flutter_tts ^4.2.5` (speech) · `http ^1.6.0` · `url_launcher ^6.3.2` ·
`web_socket_channel ^3.0.3` (app ↔ `app.py`) · `material_ui any` ·
dev: `flutter_lints ^6.0.0`, `flutter_test`.

**Phone app:** no install — MediaPipe Web 1.0.1 and the exported model are vendored
in `phone_app/`; it only needs a modern browser with camera access.

**Bundled in the repo:** trained model + labels (`model/`), MediaPipe task files,
320 webcam recordings as landmark CSVs (`data/`, 20 per sign × 14 signs + 40 `nothing`).

### Verified on this machine

```text
Python 3.12.3 · mediapipe 1.0.1 · opencv-contrib-python 5.1.0 · numpy 2.5.5
tensorflow 2.21.0 · scikit-learn 1.10 · fastapi · uvicorn · websockets  →  all imports OK
Flutter 3.50.2 / Dart 3.14.2  →  flutter pub get OK · flutter build web OK · flutter test: 13/13 passed
Model smoke test: predict on a (30×128) clip → 51 probabilities, top = "nothing" (blank clip)  ✓
app.py smoke test: GET http://127.0.0.1:8000/ → HTTP 200 (Flutter screen served)  ✓
```

## Run it

Sit so your **head, shoulders and stomach** are in frame — the app shows a hint if
you're too far / too close / off-centre. Sign with **one consistent hand** (the model
treats the other hand as a different gesture), hold a sign steadily, then lower your
hands before the next one.

### 1 · Desktop chat app (recommended)

```bash
source .venv/bin/activate          # Windows: $py = ".\.venv\Scripts\python.exe"; & $py app.py
python app.py                      # opens http://127.0.0.1:8000  (Ctrl+C to stop)
python app.py --no-browser --port 8000 --camera 1
python app.py --video clip1.mp4 clip2.mp4   # test on files instead of the webcam
```

Rebuild the screen after changing anything in `flutter_app/`:
`flutter build web --no-tree-shake-icons` (flag needed on some paths — see
[`flutter_app/README.md`](flutter_app/README.md)). The server listens on
`127.0.0.1` only, so other devices can't open it.

### 2 · Terminal translator

```bash
python predict_live.py             # Q/ESC quits, C clears words
python predict_live.py --video a.mp4 b.mp4 --headless   # print words found, no window
```

A word appears only after the same sign stays top prediction (≥70% confidence) for
**0.75 s**, and can't repeat until `nothing` is predicted / hands are lowered.

### 3 · Phone app (no computer)

```bash
python -m http.server 8080 --directory phone_app   # then open http://localhost:8080 on the phone you serve it to,
                                                    # or deploy phone_app/ to any static host (e.g. GitHub Pages)
```

Open it in Safari/Chrome, tap **Start**, grant camera access, and (on iPhone)
Share → *Add to Home Screen* to install it. After retraining, run
`python export_phone_app.py`, bump `VERSION` in `phone_app/sw.js`, and redeploy.

## Training and recording your own signs

The pretrained model runs out of the box. Retrain only if you add data.

```bash
python import_dictionary.py   # downloads sshi.sa dictionary videos → data/dictionary/<gesture>.csv
                              # (120 varied 2-s clips per gesture; ~110 MB, git-ignored)
python train_model.py         # trains 3 LSTMs (different seeds, averaged) + static RF if present
                              # → model/gesture_lstm.keras, model/labels.json  (~10 min on CPU)
python collect_data.py --list                       # what's recorded so far
python collect_data.py hello --dynamic              # record your own 2-s samples of a sign
python collect_data.py hello --dynamic --samples 20 # (two runs of 20, vary light/position between runs)
```

Recording window: click it once (keyboard focus), **SPACE** starts/pauses a sample,
**Q** quits (each sample saves immediately). All 50 signs move, so always use
`--dynamic`. Aim for ~40 samples per gesture, roughly balanced. How to perform every
sign, step by step (Arabic, with dictionary video links): [`signs_guide.md`](signs_guide.md) ·
[`new_words.md`](new_words.md) · [`recording_checklist.md`](recording_checklist.md)
(all 50 signs, which are recorded, and the exact name to type).

## How it works

| Part | Files | What it does |
|---|---|---|
| Tracking & features | `landmarks.py` | MediaPipe HandLandmarker (21 pts/hand × 2 slots) + PoseLandmarker shoulders; features are shoulder-relative, aspect-corrected |
| Live rules | `predict_live.py` | last-2 s window every few frames; 0.75 s hold at ≥70%, anti-repeat rules |
| Model | `train_model.py` | average of 3 LSTMs (seeds differ); random forest for static gestures |
| Desktop app | `app.py`, `flutter_app/` | FastAPI/WebSocket server + Flutter screen (sentence, history, accuracy test, TTS) |
| Phone app | `phone_app/`, `export_phone_app.py` | same features/rules/model ported to MediaPipe Web + plain JS |
| Data import | `import_dictionary.py`, `collect_data.py` | dictionary videos → augmented clips; own webcam recordings |
| Translations | `labels_translation.json` | English/Arabic text per gesture (`nothing` is never shown) |

**Data format:** one sample per CSV row, no header — `gesture, <128 numbers/frame…>`:
hand slot 0 (63) + hand slot 1 (63) + 2 visibility flags. Dynamic rows are
30 frames × 128 = 3840 numbers (2 s, evenly resampled). Recordings: `data/<gesture>.csv`,
dictionary clips: `data/dictionary/<gesture>.csv`.

## Project structure

```text
sign-language-translator-main/
├── app.py                  # desktop server: camera + model + serves Flutter at :8000
├── predict_live.py         # terminal live translator (+ --video --headless testing)
├── landmarks.py            # MediaPipe tracking + feature extraction (shared)
├── train_model.py          # train LSTMs/RF → model/
├── import_dictionary.py    # build clips from sshi.sa dictionary videos
├── collect_data.py         # record your own webcam samples
├── export_phone_app.py     # copy model + guides into phone_app/
├── requirements.txt        # Python dependencies (pinned, see above)
├── dictionary_signs.json   # dictionary word IDs per gesture
├── labels_translation.json # EN/AR text for the 50 signs
├── signs_guide.md / new_words.md / recording_checklist.md
├── data/                   # 320 landmark recordings (CSV, no images/video)
├── model/                  # gesture_lstm.keras · labels.json (51) · *.task trackers
├── flutter_app/            # Flutter screen (web + Android) — lib/, web/, android/, test/
├── phone_app/              # standalone phone PWA (index.html, app.js, translator.js, model.js)
├── logs/                   # created at runtime (git-ignored)
└── .venv/                  # created by you at install (git-ignored)
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `ensurepip is not available` / venv creation fails | `sudo apt install python3.12-venv` (Debian/Ubuntu), or use `virtualenv .venv -p python3.12` |
| `ModuleNotFoundError: cv2` / weird OpenCV errors | install only `opencv-contrib-python` — never both OpenCV packages; reinstall inside `.venv` |
| MediaPipe API errors (`mp.solutions` missing) | use the pinned `mediapipe==1.0.1` in a fresh venv; don't reuse a system install |
| `fastapi`/`uvicorn` not found | you're on system Python — activate `.venv` (`source .venv/bin/activate`) first |
| `flutter: command not found` | `export PATH="$HOME/flutter/bin:$PATH"` (adjust path) · screen-less modes don't need Flutter |
| `app.py` says the Flutter app "isn't built yet" | `cd flutter_app && flutter pub get && flutter build web --no-tree-shake-icons` |
| Camera won't open / black picture | grant browser/camera permission, close other apps using the webcam, try `--camera 1` |
| Signs not recognised | head+shoulders+stomach in frame, sign with your recorded hand, hold 0.75 s+, then lower hands; record your own samples to adapt |
| Port 8000 busy | `python app.py --port 8080` |

## Deployment

- **This computer (desktop):** install → build Flutter web → `python app.py` →
  open <http://127.0.0.1:8000>. Stop with Ctrl+C.
- **Phone, no computer:** deploy the `phone_app/` folder to any static host
  (e.g. GitHub Pages from a `gh-pages` branch: `git subtree split --prefix phone_app -b gh-pages`
  then push) and open it in the phone browser. The Flutter screen alone cannot
  translate — it needs `app.py` beside a webcam.
- **Android emulator:** see [`flutter_app/README.md`](flutter_app/README.md)
  (build with `--dart-define=SERVER=http://10.0.2.2:8000`).

## Credits

- Dictionary signs & videos: Saudi Association for Hearing Impairment — <https://sshi.sa>
  (cite it as the data source in any report).
- Tracking: [MediaPipe](https://ai.google.dev/edge/mediapipe) · Model: TensorFlow/Keras LSTM ·
  Desktop server: FastAPI/Uvicorn · Screen: Flutter.

## Author

**Chandan** — <https://github.com/chandanthapa-07> ·
[sign-language-translator-main](https://github.com/chandanthapa-07/sign-language-translator-main)
