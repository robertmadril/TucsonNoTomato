import json

from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload

from app.core.auth import get_current_user
from app.core.database import get_db
from app.core.storage import get_photo_url, upload_photo
from app.models.sandwich import Like, Sandwich, SandwichPhoto
from app.models.user import User
from app.schemas.sandwich import FeedResponse, SandwichCreate, SandwichResponse

router = APIRouter(prefix="/sandwiches", tags=["sandwiches"])


def _serialize_sandwich(sandwich: Sandwich, current_user_id: int) -> dict:
    return {
        "id": sandwich.id,
        "title": sandwich.title,
        "description": sandwich.description,
        "ingredients": json.loads(sandwich.ingredients),
        "location_name": sandwich.location_name,
        "latitude": sandwich.latitude,
        "longitude": sandwich.longitude,
        "created_at": sandwich.created_at,
        "user_id": sandwich.user_id,
        "username": sandwich.user.username,
        "photos": [
            {"id": p.id, "url": get_photo_url(p.photo_key), "sort_order": p.sort_order}
            for p in sorted(sandwich.photos, key=lambda p: p.sort_order)
        ],
        "like_count": len(sandwich.likes),
        "liked_by_me": any(l.user_id == current_user_id for l in sandwich.likes),
    }


@router.post("", response_model=SandwichResponse, status_code=201)
def create_sandwich(
    body: SandwichCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    sandwich = Sandwich(
        user_id=current_user.id,
        title=body.title,
        description=body.description,
        ingredients=json.dumps(body.ingredients),
        location_name=body.location_name,
        latitude=body.latitude,
        longitude=body.longitude,
    )
    db.add(sandwich)
    db.commit()
    db.refresh(sandwich)
    return _serialize_sandwich(sandwich, current_user.id)


@router.post("/{sandwich_id}/photos", response_model=SandwichResponse)
async def add_photo(
    sandwich_id: int,
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    sandwich = (
        db.query(Sandwich)
        .options(joinedload(Sandwich.photos), joinedload(Sandwich.likes))
        .filter(Sandwich.id == sandwich_id)
        .first()
    )
    if not sandwich:
        raise HTTPException(status_code=404, detail="Sandwich not found")
    if sandwich.user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not your sandwich")

    key = await upload_photo(file)
    max_order = max((p.sort_order for p in sandwich.photos), default=-1)
    photo = SandwichPhoto(
        sandwich_id=sandwich.id, photo_key=key, sort_order=max_order + 1
    )
    db.add(photo)
    db.commit()
    db.refresh(sandwich)
    return _serialize_sandwich(sandwich, current_user.id)


@router.get("/{sandwich_id}", response_model=SandwichResponse)
def get_sandwich(
    sandwich_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    sandwich = (
        db.query(Sandwich)
        .options(
            joinedload(Sandwich.user),
            joinedload(Sandwich.photos),
            joinedload(Sandwich.likes),
        )
        .filter(Sandwich.id == sandwich_id)
        .first()
    )
    if not sandwich:
        raise HTTPException(status_code=404, detail="Sandwich not found")
    return _serialize_sandwich(sandwich, current_user.id)


@router.post("/{sandwich_id}/like", status_code=204)
def like_sandwich(
    sandwich_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if not db.query(Sandwich).filter(Sandwich.id == sandwich_id).first():
        raise HTTPException(status_code=404, detail="Sandwich not found")

    existing = (
        db.query(Like)
        .filter(Like.sandwich_id == sandwich_id, Like.user_id == current_user.id)
        .first()
    )
    if existing:
        return

    db.add(Like(user_id=current_user.id, sandwich_id=sandwich_id))
    db.commit()


@router.delete("/{sandwich_id}/like", status_code=204)
def unlike_sandwich(
    sandwich_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    like = (
        db.query(Like)
        .filter(Like.sandwich_id == sandwich_id, Like.user_id == current_user.id)
        .first()
    )
    if like:
        db.delete(like)
        db.commit()
