import pytest

from tests.conftest import requires_db


@requires_db
@pytest.mark.asyncio
async def test_create_user(client):
    response = await client.post(
        "/users/",
        json={"name": "Test User", "email": "test@example.com"},
    )
    assert response.status_code == 201
    data = response.json()
    assert data["name"] == "Test User"
    assert data["email"] == "test@example.com"
    assert "id" in data


@requires_db
@pytest.mark.asyncio
async def test_create_user_duplicate_email(client):
    await client.post(
        "/users/",
        json={"name": "First", "email": "dup@example.com"},
    )
    response = await client.post(
        "/users/",
        json={"name": "Second", "email": "dup@example.com"},
    )
    assert response.status_code == 409


@requires_db
@pytest.mark.asyncio
async def test_list_users(client):
    response = await client.get("/users/")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)


@requires_db
@pytest.mark.asyncio
async def test_get_user(client):
    create_response = await client.post(
        "/users/",
        json={"name": "Get User", "email": "get@example.com"},
    )
    user_id = create_response.json()["id"]

    response = await client.get(f"/users/{user_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["name"] == "Get User"


@requires_db
@pytest.mark.asyncio
async def test_get_user_not_found(client):
    response = await client.get("/users/00000000-0000-0000-0000-000000000000")
    assert response.status_code == 404
