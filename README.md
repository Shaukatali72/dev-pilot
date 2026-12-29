# DevPilot

A mobile developer workspace for advisory code review. An independent **Flutter + Python FastAPI** portfolio project, with optional model-backed code review and a fixture evaluation harness.

## Screenshots

Flutter-rendered captures at a 390 × 844 logical viewport, using a deterministic review fixture. These are screenshots of the implemented widgets, not device captures or results of a live AI model.

| Review workspace | Findings | Finding detail |
| --- | --- | --- |
| <img src="docs/screenshots/review.png" width="230" alt="Review workspace"/> | <img src="docs/screenshots/findings.png" width="230" alt="Findings"/> | <img src="docs/screenshots/finding-detail.png" width="230" alt="Finding detail"/> |

| Evaluation harness |
| --- |
| <img src="docs/screenshots/evaluation.png" width="230" alt="Evaluation harness"/> |

### Design direction

The concept board is a design target rather than a screenshot; repository selection and patch workflows remain planned.

![DevPilot six-screen design concept](docs/design/concept.png)

## Implemented
- Code review input and loadable Dart sample.
- Typed REST API, Riverpod controller, loading and error states.
- Advisory checks for potentially hardcoded credentials, insecure HTTP and async lifecycle issues.
- Finding detail with severity, line number and recommendation.
- Optional OpenAI advisory review with server-side credentials, validated responses and heuristic fallback.
- Evaluation harness runs synthetic examples and compares actual findings with expected rules.
- Automated backend and widget tests.

## Architecture

```text
Flutter UI → Riverpod controller → ReviewRepository → FastAPI
                                                   ↓
                                         Heuristic review engine
```

The review engine does not execute submitted code or store it. The default engine is a text heuristic, not an AST analyzer or full security scanner. With configuration, an external model may receive submitted code; use only non-confidential samples. False positives and false negatives are possible. Use the official Dart analyzer and tests to validate actual changes. Do not submit confidential code or deploy the unauthenticated development API publicly.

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
- AST-based analyzer and human-approved patches.
- Prompt versioning, repository-level test execution and iterative feedback.
- Identity, persistence, rate limiting, secure deployment and device builds.

No employer code, data, assets, credentials or proprietary business logic are included.

## Hosted reviewer sandbox

Python service code stays in `backend/` in this repository; Flutter remains in `lib/`. See [deployment instructions](DEPLOYMENT.md) and the [Render Blueprint](render.yaml). The protected HTTPS gateway is deployed as a free Docker web service on Render. [Live health check](https://shaukatali-dev-pilot-api.onrender.com/health). Verified HTTP 200 for health and HTTP 401 for an unauthenticated application request on 29 December 2026. Live OpenAI calls and native-device connections have not been verified. Configure model/key only in server environment secrets. Free Render instances have ephemeral storage and cold starts.

**Verification scope:** Flutter static analysis, widget tests and deterministic screen captures; no claim of physical-device release certification or complete concept-board parity.
