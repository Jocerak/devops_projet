from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List, Optional
import os

# Modèle de données pour une tâche
class Task(BaseModel):
    id: int
    title: str
    description: Optional[str] = None
    completed: bool = False

# Base de données en mémoire (pour la démo)
tasks = [
    Task(id=1, title="Configurer Jenkins", description="Mettre en place le pipeline CI/CD", completed=False),
    Task(id=2, title="Écrire le Terraform", description="Définir l'infrastructure cloud", completed=True),
]

app = FastAPI(
    title="DevOps Microservice API",
    version=os.environ.get("APP_VERSION", "2.0.0"),
    description="API de gestion de tâches pour la démonstration DevOps professionnelle."
)

@app.get("/", tags=["Root"])
def read_root():
    """Endpoint de base pour vérifier que l'API est en ligne."""
    return {"message": "API de gestion de tâches en ligne", "version": app.version}

@app.get("/tasks", response_model=List[Task], tags=["Tasks"])
def get_tasks():
    """Récupère la liste de toutes les tâches."""
    return tasks

@app.get("/tasks/{task_id}", response_model=Task, tags=["Tasks"])
def get_task(task_id: int):
    """Récupère une tâche spécifique par son ID."""
    for task in tasks:
        if task.id == task_id:
            return task
    raise HTTPException(status_code=404, detail="Tâche non trouvée")

# ... (Les autres endpoints POST, PUT, DELETE seraient ajoutés pour une API complète)
