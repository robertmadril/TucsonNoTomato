from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "TucsonNoTomato"
    debug: bool = False

    # Database
    database_url: str = "postgresql://tucson:tucson@localhost:5432/tucson"

    # Auth
    secret_key: str = "change-me-in-production"
    access_token_expire_minutes: int = 60 * 24 * 7  # 1 week

    # S3-compatible object storage
    s3_endpoint_url: str = "http://localhost:9000"
    s3_access_key: str = "minioadmin"
    s3_secret_key: str = "minioadmin"
    s3_bucket_name: str = "sandwich-photos"
    s3_region: str = "us-east-1"

    model_config = {"env_prefix": "TNT_"}


settings = Settings()
