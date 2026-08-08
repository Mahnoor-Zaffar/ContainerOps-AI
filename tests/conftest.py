import httpx
import pytest
import pytest_asyncio
from httpx import ASGITransport

from app.main import app


@pytest_asyncio.fixture
async def client():
    transport = ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac


def is_db_available():
    """Check if database is available for integration tests."""
    import os

    return os.getenv("DATABASE_URL") is not None


requires_db = pytest.mark.skipif(
    not is_db_available(), reason="Database not available for integration tests"
)
