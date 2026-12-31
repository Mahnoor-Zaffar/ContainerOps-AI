import os

import httpx
import pytest
import pytest_asyncio
from httpx import ASGITransport

from app.main import app


def is_db_available():
    """Check if database is available for integration tests."""
    return os.getenv("DATABASE_URL") is not None


requires_db = pytest.mark.skipif(
    not is_db_available(), reason="Database not available for integration tests"
)


@pytest_asyncio.fixture
async def client():
    transport = ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as ac:
        if not is_db_available():
            yield ac
            return
        # ASGITransport does not run startup and shutdown. Running them here creates
        # the tables, and closes the pool before pytest closes the test's event loop.
        async with app.router.lifespan_context(app):
            yield ac
