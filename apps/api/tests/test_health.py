from importlib.metadata import version

from fastapi.testclient import TestClient

from pridwen.main import app


def test_health_reports_status_and_version() -> None:
    response = TestClient(app).get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok", "version": version("pridwen-api")}
