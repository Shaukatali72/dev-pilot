# DevPilot

A mobile developer workspace for advisory code review. An independent **Flutter + Python FastAPI** portfolio project, currently at its first working integration milestone.

## Screenshots

Flutter-rendered captures at a 390 × 844 logical viewport, using a deterministic review fixture. These are screenshots of the implemented widgets, not device captures or results of a live AI model.

| Review workspace | Findings | Finding detail |
| --- | --- | --- |
| <img src="docs/screenshots/review.png" width="230" alt="Code review workspace"/> | <img src="docs/screenshots/findings.png" width="230" alt="Review findings"/> | <img src="docs/screenshots/finding-detail.png" width="230" alt="Finding detail"/> |

### Design direction

The intended product includes additional repository and evaluation flows. These mockups are **planned features**, not screenshots of implemented functionality.

![DevPilot six-screen design concept](docs/design/concept.png)

## Implemented
- Code review input and loadable Dart sample.
- Typed REST API, Riverpod controller, loading and error states.
- Advisory checks for potentially hardcoded credentials, insecure HTTP and async lifecycle issues.
- Finding detail with severity, line number and recommendation.
- Automated backend and widget tests.

## Architecture

```text
Flutter UI → Riverpod controller → ReviewRepository → FastAPI
                                                   ↓
                                         Heuristic review engine
```

The review engine does not execute submitted code or store it. It is a simple text heuristic, not an AST analyzer, full security scanner, or live AI reviewer. False positives and false negatives are possible. Use the official Dart analyzer and tests to validate actual changes. Do not submit confidential code or deploy the unauthenticated development API publicly.

## Run locally

Prerequisites: Flutter 3.47.8 / Dart 3.13.7, Python 3.13.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r backend/requirements.txt
python -m uvicorn backend.app:app --host 127.0.0.1 --port 8001
```

In another terminal:

```bash
flutter pub get
flutter run
```

Default API URL: Android emulator `http://10.0.2.2:8001`; iOS simulator `http://127.0.0.1:8001`. Use `--dart-define=DEVPILOT_API_URL=https://your-dev-api.example` for an alternate backend. Android permits HTTP in debug only.

## Verification

```bash
python -m pytest -q backend/tests
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Roadmap

- Authorized GitHub repository and PR integration.
- AST-based analyzer and live AI review with human-approved patches.
- Evaluation harness, prompt versioning, iterative feedback and validation.
- Identity, persistence, rate limiting, secure deployment and device builds.

No employer code, data, assets, credentials or proprietary business logic are included.
