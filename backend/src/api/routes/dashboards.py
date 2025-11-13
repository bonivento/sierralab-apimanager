"""
Dashboard routes
"""
from fastapi import APIRouter

router = APIRouter()


@router.get("/")
async def list_dashboards():
    """List all dashboards"""
    return {"dashboards": []}


@router.post("/")
async def create_dashboard(dashboard_data: dict):
    """Create new dashboard"""
    return {"message": "Dashboard created"}


@router.get("/{dashboard_id}")
async def get_dashboard(dashboard_id: str):
    """Get dashboard details"""
    return {"id": dashboard_id, "widgets": []}
