from fastapi import FastAPI

from app.api.routes.health import router as health_router
from app.core.config import settings


def create_app() -> FastAPI:
    """Create and configure the FastAPI application instance."""
    app = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        description=(
            "Optional companion research API for Yaadasht. "
            "Core cognitive screening runs offline on mobile."
        ),
    )
    app.include_router(health_router, prefix=settings.api_prefix)
    return app


app = create_app()
