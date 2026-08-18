from fastapi import APIRouter, Depends

from app.core.dependencies import require_role


router = APIRouter(
    prefix="/admin",
    tags=["Admin"],
)


@router.get("/dashboard")
def admin_dashboard(
    current_user: dict = Depends(
        require_role("admin")
    ),
):
    return {
        "message": "Welcome to the Admin Dashboard",
        "user_id": current_user["user_id"],
        "role": current_user["role"],
    }