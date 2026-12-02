from fastapi.testclient import TestClient

from app.main import app


def test_health_endpoint() -> None:
    """Verify /api/v1/health returns HTTP 200 and expected service metadata."""
    client = TestClient(app)
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "service": "yaadasht-backend",
        "version": "0.1.0",
    }
