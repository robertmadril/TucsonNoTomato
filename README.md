# TucsonNoTomato

A social mobile app for sharing sandwiches — think Untappd, but for sandwiches. Users share the ingredients, location, and photos of sandwiches they make. Friends can view and like posts in a feed.

## Project Structure

```
TucsonNoTomato/
├── ios/                    # SwiftUI iOS application
│   └── TucsonNoTomato/
├── backend/                # FastAPI Python backend
│   ├── app/
│   │   ├── api/            # API route handlers
│   │   ├── models/         # SQLAlchemy database models
│   │   ├── schemas/        # Pydantic request/response schemas
│   │   └── core/           # Config, auth, dependencies
│   ├── migrations/         # Alembic database migrations
│   └── tests/
├── infra/                  # Infrastructure configuration
│   └── terraform/
└── docker-compose.yml      # Local development environment
```

## Tech Stack

- **iOS**: Swift 5.9+, SwiftUI, Combine
- **Backend**: Python 3.12, FastAPI, SQLAlchemy, Alembic
- **Database**: PostgreSQL 16
- **Object Storage**: S3-compatible (AWS S3 / MinIO for local dev)
- **Infrastructure**: Terraform, Docker

## Local Development

### Backend

```bash
docker compose up -d
```

This starts PostgreSQL, MinIO (S3-compatible storage), and the FastAPI backend at `http://localhost:8000`.

API docs available at `http://localhost:8000/docs`.

### iOS

Open `ios/TucsonNoTomato.xcodeproj` in Xcode 15+ and run on a simulator or device. Point the app at `http://localhost:8000` for local backend development.
