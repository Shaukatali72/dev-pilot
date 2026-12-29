from fastapi.testclient import TestClient
from backend import app as service


def test_configured_ai_review_returns_validated_report(monkeypatch):
    monkeypatch.setattr(service.ai, "configured", lambda: True)
    monkeypatch.setattr(service.ai, "json_completion", lambda *_: {
        "findings": [{"rule": "model_review", "severity": "low", "line": 1,
                      "title": "Consider clarity", "recommendation": "Use clear names."}]
    })
    result = TestClient(service.app).post("/v1/reviews", json={"code": "void main() {}"})
    assert result.status_code == 200
    assert result.json()["mode"] == "live"
    assert result.json()["findings"][0]["line"] == 1


def test_suspected_secret_never_sent_to_model(monkeypatch):
    monkeypatch.setattr(service.ai, "configured", lambda: True)
    def unexpected(*_):
        raise AssertionError("must not transmit suspected credential")
    monkeypatch.setattr(service.ai, "json_completion", unexpected)
    response = TestClient(service.app).post("/v1/reviews", json={"code": "final apiKey = 'fake-secret-example';"})
    assert response.json()["mode"] == "heuristic"
    assert "fake-secret-example" not in response.text
