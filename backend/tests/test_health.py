from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health():
    response = client.get('/v1/health')
    assert response.status_code == 200
    assert response.json()['status'] == 'ok'


def test_provider_list_is_public_and_reports_configuration():
    response = client.get('/v1/ai/providers')
    assert response.status_code == 200
    assert {item['id'] for item in response.json()['providers']} == {'anthropic', 'openai', 'compatible'}
