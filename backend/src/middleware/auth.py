"""
Authentication middleware
"""
from typing import Callable

from fastapi import Request, Response
from starlette.middleware.base import BaseHTTPMiddleware

from src.utils.logger import get_logger

logger = get_logger(__name__)


class AuthMiddleware(BaseHTTPMiddleware):
    """
    Middleware for handling authentication
    Note: Actual authentication is handled by API Gateway Cognito Authorizer
    This middleware extracts user information from the request context
    """

    async def dispatch(self, request: Request, call_next: Callable) -> Response:
        """
        Extract and set user information from API Gateway

        Args:
            request: HTTP request
            call_next: Next middleware or route handler

        Returns:
            HTTP response
        """
        # Extract user info from API Gateway authorizer context
        # This is populated by the Cognito authorizer
        request.state.user = None
        request.state.tenant_id = None

        # Check for authorization context (populated by API Gateway)
        if hasattr(request, "scope") and "aws.event" in request.scope:
            event = request.scope["aws.event"]
            request_context = event.get("requestContext", {})
            authorizer = request_context.get("authorizer", {})

            if authorizer:
                claims = authorizer.get("claims", {})
                request.state.user = claims.get("sub")
                request.state.tenant_id = claims.get("custom:tenant_id")
                request.state.user_email = claims.get("email")
                request.state.user_role = claims.get("custom:role", "user")

                logger.debug(
                    "User authenticated",
                    extra={
                        "user_id": request.state.user,
                        "tenant_id": request.state.tenant_id,
                    }
                )

        response = await call_next(request)
        return response
