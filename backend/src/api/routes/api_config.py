"""
API Configuration routes
"""
from fastapi import APIRouter

router = APIRouter()


@router.get("/")
async def list_api_configs():
    """List all API configurations"""
    return {"configurations": []}


@router.post("/")
async def create_api_config(config_data: dict):
    """Create new API configuration"""
    return {"message": "API configuration created"}
