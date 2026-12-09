"""Application settings.

Reads configuration from environment variables and from a local `.env` file.
Nothing secret is hardcoded here: the values below are only *defaults for
development* and are overridden by `.env`.
"""
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # Where to read values from. Real environment variables win over .env.
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    ENV: str = "dev"  # dev | test | prod
    # SQLAlchemy URL. "postgresql+psycopg" = PostgreSQL via the psycopg 3 driver.
    DATABASE_URL: str = "postgresql+psycopg://postgres:postgres@localhost:5432/queueless"
    # Used in the auth phase to sign JWTs. MUST be overridden in .env.
    JWT_SECRET: str = "change-me"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_MINUTES: int = 60 * 24
    EWMA_ALPHA: float = Field(default=0.3, gt=0, le=1)
    # Comma-separated; `:*` is limited to numeric local development ports.
    CORS_ORIGINS: str = "http://localhost:*,http://127.0.0.1:*"


settings = Settings()
