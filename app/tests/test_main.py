import pytest
from httpx import AsyncClient
from app.src.main import app

# Utilisation de pytest-asyncio pour tester les endpoints asynchrones
@pytest.mark.asyncio
async def test_read_root():
    """Vérifie l'endpoint racine de l'API."""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        response = await ac.get("/")
    assert response.status_code == 200
    assert "API de gestion de tâches en ligne" in response.json()["message"]

@pytest.mark.asyncio
async def test_get_tasks():
    """Vérifie l'endpoint de récupération de toutes les tâches."""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        response = await ac.get("/tasks")
    assert response.status_code == 200
    data = response.json()
    assert len(data) == 2
    assert data[0]["title"] == "Configurer Jenkins"

@pytest.mark.asyncio
async def test_get_single_task_success():
    """Vérifie la récupération d'une tâche existante."""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        response = await ac.get("/tasks/1")
    assert response.status_code == 200
    assert response.json()["title"] == "Configurer Jenkins"

@pytest.mark.asyncio
async def test_get_single_task_not_found():
    """Vérifie le cas où la tâche n'existe pas (404)."""
    async with AsyncClient(app=app, base_url="http://test") as ac:
        response = await ac.get("/tasks/999")
    assert response.status_code == 404
    assert response.json()["detail"] == "Tâche non trouvée"
