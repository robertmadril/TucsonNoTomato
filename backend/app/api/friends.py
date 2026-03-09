from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.auth import get_current_user
from app.core.database import get_db
from app.models.user import User, friendships
from app.schemas.user import UserResponse

router = APIRouter(prefix="/friends", tags=["friends"])


@router.get("", response_model=list[UserResponse])
def list_friends(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    friend_ids = [
        row[0]
        for row in db.query(friendships.c.friend_id)
        .filter(friendships.c.user_id == current_user.id)
        .all()
    ]
    return db.query(User).filter(User.id.in_(friend_ids)).all()


@router.post("/{user_id}", status_code=204)
def add_friend(
    user_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if user_id == current_user.id:
        raise HTTPException(status_code=400, detail="Cannot friend yourself")

    target = db.query(User).filter(User.id == user_id).first()
    if not target:
        raise HTTPException(status_code=404, detail="User not found")

    existing = (
        db.execute(
            friendships.select().where(
                friendships.c.user_id == current_user.id,
                friendships.c.friend_id == user_id,
            )
        ).first()
    )
    if existing:
        return

    # Symmetric friendship
    db.execute(
        friendships.insert().values(user_id=current_user.id, friend_id=user_id)
    )
    db.execute(
        friendships.insert().values(user_id=user_id, friend_id=current_user.id)
    )
    db.commit()


@router.delete("/{user_id}", status_code=204)
def remove_friend(
    user_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    db.execute(
        friendships.delete().where(
            friendships.c.user_id == current_user.id,
            friendships.c.friend_id == user_id,
        )
    )
    db.execute(
        friendships.delete().where(
            friendships.c.user_id == user_id,
            friendships.c.friend_id == current_user.id,
        )
    )
    db.commit()
