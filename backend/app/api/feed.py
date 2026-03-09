from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session, joinedload

from app.core.auth import get_current_user
from app.core.database import get_db
from app.models.sandwich import Sandwich
from app.models.user import User, friendships
from app.api.sandwiches import _serialize_sandwich

router = APIRouter(prefix="/feed", tags=["feed"])


@router.get("")
def get_feed(
    limit: int = Query(default=20, le=50),
    before_id: int | None = Query(default=None),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return sandwiches from the current user's friends, newest first."""
    friend_ids = [
        row[0]
        for row in db.query(friendships.c.friend_id)
        .filter(friendships.c.user_id == current_user.id)
        .all()
    ]
    friend_ids.append(current_user.id)  # include own posts

    query = (
        db.query(Sandwich)
        .options(
            joinedload(Sandwich.user),
            joinedload(Sandwich.photos),
            joinedload(Sandwich.likes),
        )
        .filter(Sandwich.user_id.in_(friend_ids))
        .order_by(Sandwich.id.desc())
    )

    if before_id is not None:
        query = query.filter(Sandwich.id < before_id)

    sandwiches = query.limit(limit + 1).all()

    # deduplicate from joinedload
    seen = set()
    unique = []
    for s in sandwiches:
        if s.id not in seen:
            seen.add(s.id)
            unique.append(s)

    has_more = len(unique) > limit
    items = unique[:limit]

    return {
        "items": [_serialize_sandwich(s, current_user.id) for s in items],
        "next_cursor": str(items[-1].id) if has_more and items else None,
    }
