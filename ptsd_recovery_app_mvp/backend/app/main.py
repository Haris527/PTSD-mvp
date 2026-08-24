from fastapi import FastAPI

from app.routers.activities import router as activities_router
from app.routers.admin import router as admin_router
from app.routers.assessment import router as assessment_router
from app.routers.auth import router as auth_router
from app.routers.connections import router as connections_router
from app.routers.content import router as content_router
from app.routers.guidance import router as guidance_router
from app.routers.progress import router as progress_router
from app.routers.therapist_dashboard import router as therapist_dashboard_router
from app.routers.triggers import router as triggers_router


app = FastAPI()


app.include_router(auth_router)
app.include_router(admin_router)
app.include_router(assessment_router)
app.include_router(activities_router)
app.include_router(progress_router)
app.include_router(triggers_router)
app.include_router(content_router)
app.include_router(connections_router)
app.include_router(therapist_dashboard_router)
app.include_router(guidance_router)