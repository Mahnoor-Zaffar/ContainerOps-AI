import pytest

from tests.conftest import requires_db


@pytest.mark.asyncio
async def test_health_returns_200(client):
    response = await client.get("/health")
    assert response.status_code == 200


@pytest.mark.asyncio
async def test_health_returns_status(client):
    response = await client.get("/health")
    data = response.json()
    assert "status" in data
    assert "version" in data
    assert "database" in data


@requires_db
@pytest.mark.asyncio
async def test_health_database_connected(client):
    response = await client.get("/health")
    data = response.json()
    assert data["database"] == "connected"
