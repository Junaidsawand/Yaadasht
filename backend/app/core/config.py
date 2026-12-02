from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Application settings loaded from environment variables when present."""

    app_name: str = "Yaadasht Research Companion API"
    app_version: str = "0.1.0"
    api_prefix: str = "/api/v1"


settings = Settings()
