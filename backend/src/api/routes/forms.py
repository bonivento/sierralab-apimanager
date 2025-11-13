"""
Forms API routes
"""
from typing import List

from fastapi import APIRouter, Depends, HTTPException, Request
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from src.models.forms import Form, FormField, FormSubmission
from src.utils.database import get_db
from src.utils.logger import get_logger

logger = get_logger(__name__)
router = APIRouter()


@router.get("/")
async def list_forms(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """
    List all forms for the current tenant
    """
    tenant_id = getattr(request.state, "tenant_id", None)
    if not tenant_id:
        raise HTTPException(status_code=401, detail="Tenant ID not found")

    result = await db.execute(
        select(Form).where(Form.tenant_id == tenant_id).where(Form.is_active == True)
    )
    forms = result.scalars().all()

    return {"forms": [{"id": f.id, "name": f.name, "description": f.description} for f in forms]}


@router.post("/")
async def create_form(
    request: Request,
    form_data: dict,
    db: AsyncSession = Depends(get_db)
):
    """
    Create a new form
    """
    tenant_id = getattr(request.state, "tenant_id", None)
    user_id = getattr(request.state, "user", None)

    if not tenant_id or not user_id:
        raise HTTPException(status_code=401, detail="Authentication required")

    form = Form(
        name=form_data.get("name"),
        description=form_data.get("description"),
        tenant_id=tenant_id,
        created_by=user_id,
    )

    db.add(form)
    await db.flush()

    # Add fields
    for field_data in form_data.get("fields", []):
        field = FormField(
            form_id=form.id,
            field_name=field_data.get("field_name"),
            field_label=field_data.get("field_label"),
            field_type=field_data.get("field_type"),
            is_required=field_data.get("is_required", False),
            column_name=field_data.get("column_name"),
            order=field_data.get("order", 0),
            validation_rules=field_data.get("validation_rules"),
        )
        db.add(field)

    await db.commit()

    return {"id": form.id, "name": form.name, "message": "Form created successfully"}


@router.get("/{form_id}")
async def get_form(
    form_id: str,
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """
    Get form details
    """
    tenant_id = getattr(request.state, "tenant_id", None)

    result = await db.execute(
        select(Form).where(Form.id == form_id).where(Form.tenant_id == tenant_id)
    )
    form = result.scalar_one_or_none()

    if not form:
        raise HTTPException(status_code=404, detail="Form not found")

    # Get fields
    fields_result = await db.execute(
        select(FormField).where(FormField.form_id == form_id).order_by(FormField.order)
    )
    fields = fields_result.scalars().all()

    return {
        "id": form.id,
        "name": form.name,
        "description": form.description,
        "fields": [
            {
                "id": f.id,
                "field_name": f.field_name,
                "field_label": f.field_label,
                "field_type": f.field_type,
                "is_required": f.is_required,
                "validation_rules": f.validation_rules,
                "order": f.order,
            }
            for f in fields
        ],
    }


@router.post("/{form_id}/submit")
async def submit_form(
    form_id: str,
    request: Request,
    submission_data: dict,
    db: AsyncSession = Depends(get_db)
):
    """
    Submit form data
    """
    tenant_id = getattr(request.state, "tenant_id", None)
    user_id = getattr(request.state, "user", None)

    # Verify form exists
    result = await db.execute(
        select(Form).where(Form.id == form_id).where(Form.tenant_id == tenant_id)
    )
    form = result.scalar_one_or_none()

    if not form:
        raise HTTPException(status_code=404, detail="Form not found")

    # Create submission
    submission = FormSubmission(
        form_id=form_id,
        tenant_id=tenant_id,
        data=submission_data.get("data", {}),
        submitted_by=user_id,
    )

    db.add(submission)
    await db.commit()

    return {
        "id": submission.id,
        "form_id": form_id,
        "status": submission.status,
        "message": "Form submitted successfully"
    }
