from fastapi.testclient import TestClient
from backend.app import app

client = TestClient(app)


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_insecure_transport_reports_line():
    result = client.post("/v1/reviews", json={"code": "void main() {\n final url = 'http://example.org';\n}"})
    assert result.status_code == 200
    assert any(f["rule"] == "insecure_transport" and f["line"] == 2 for f in result.json()["findings"])


def test_secret_is_never_echoed():
    code = "final apiKey = 'example-not-a-real-secret';"
    result = client.post("/v1/reviews", json={"code": code})
    assert result.status_code == 200
    assert result.json()["findings"][0]["rule"] == "possible_secret"
    assert "example-not-a-real-secret" not in result.text


def test_async_lifecycle_candidate():
    result = client.post("/v1/reviews", json={"code": "Future<void> load() async {\n await fetch();\n setState(() {});\n}"})
    assert any(f["rule"] == "async_lifecycle" for f in result.json()["findings"])


def test_mounted_guard_avoids_lifecycle_warning():
    result = client.post("/v1/reviews", json={"code": "Future<void> load() async {\n await fetch();\n if (!mounted) return;\n setState(() {});\n}"})
    assert result.json()["findings"] == []


def test_empty_input_is_invalid():
    assert client.post("/v1/reviews", json={"code": "  "}).status_code == 422
