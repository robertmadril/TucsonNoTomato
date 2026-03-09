import uuid

import boto3
from fastapi import UploadFile

from app.core.config import settings


def get_s3_client():
    return boto3.client(
        "s3",
        endpoint_url=settings.s3_endpoint_url,
        aws_access_key_id=settings.s3_access_key,
        aws_secret_access_key=settings.s3_secret_key,
        region_name=settings.s3_region,
    )


async def upload_photo(file: UploadFile) -> str:
    """Upload a photo to S3 and return the object key."""
    ext = file.filename.rsplit(".", 1)[-1] if file.filename else "jpg"
    key = f"photos/{uuid.uuid4().hex}.{ext}"
    content = await file.read()

    client = get_s3_client()
    client.put_object(
        Bucket=settings.s3_bucket_name,
        Key=key,
        Body=content,
        ContentType=file.content_type or "image/jpeg",
    )
    return key


def get_photo_url(key: str) -> str:
    """Generate a presigned URL for a photo."""
    client = get_s3_client()
    return client.generate_presigned_url(
        "get_object",
        Params={"Bucket": settings.s3_bucket_name, "Key": key},
        ExpiresIn=3600,
    )
