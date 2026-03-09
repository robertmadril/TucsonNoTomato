from fastapi import FastAPI

from app.api import auth, feed, friends, sandwiches
from app.core.config import settings

app = FastAPI(title=settings.app_name, docs_url="/docs", redoc_url="/redoc")

app.include_router(auth.router, prefix="/api")
app.include_router(sandwiches.router, prefix="/api")
app.include_router(feed.router, prefix="/api")
app.include_router(friends.router, prefix="/api")


@app.get("/health")
def health():
    return {"status": "ok"}
