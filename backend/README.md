# Playxera Backend API — Phase 1 Foundation

This is the NestJS backend foundation for the **Playxera** Online Sports Platform.

## 1. Requirements

- **Node.js**: v18+ (tested on v24)
- **npm**: v9+
- **MySQL Database**: v8.0+ running on port 3306

---

## 2. Environment Setup

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Configure your `.env` parameters:

```env
NODE_ENV=development
PORT=3000

DATABASE_URL="mysql://root:password@localhost:3306/playxera"

JWT_ACCESS_SECRET="change_this_access_secret"
JWT_REFRESH_SECRET="change_this_refresh_secret"

JWT_ACCESS_EXPIRES_IN="15m"
JWT_REFRESH_EXPIRES_IN="7d"
```

---

## 3. Installing Dependencies

Inside the `backend/` folder:

```bash
npm install
```

---

## 4. Database Setup & Prisma Migration

1. Ensure MySQL is running on port `3306` and database `playxera` exists or your database user has permission to create databases.
2. Generate Prisma Client:

```bash
npx prisma generate
```

3. Run database migrations:

```bash
npx prisma migrate dev --name init
```

4. Seed the initial sports, game rules, and achievements:

```bash
npm run seed
```

---

## 5. Running the Application

### Development Mode

```bash
npm run start:dev
```

### Production Build & Run

```bash
npm run build
npm run start:prod
```

---

## 6. Health Check API

To verify server health and database connectivity:

```http
GET http://localhost:3000/api/v1/health
```

### Response Example (DB Connected):

```json
{
  "status": "ok",
  "service": "Playxera Backend",
  "database": "connected",
  "timestamp": "2026-09-02T22:00:00.000Z"
}
```

### Response Example (Error / DB Disconnected):

```json
{
  "success": false,
  "statusCode": 503,
  "message": {
    "status": "error",
    "service": "Playxera Backend",
    "database": "disconnected",
    "timestamp": "2026-09-02T22:00:00.000Z"
  },
  "timestamp": "2026-09-02T22:00:00.000Z",
  "path": "/api/v1/health"
}
```

---

## 7. Database Models Summary

- **User**: Authentication, Roles (`PLAYER`, `ORGANIZER`, `COACH`, `ADMIN`), status.
- **PlayerProfile**: Specific metadata for players.
- **OrganizerProfile**: Specific metadata for tournament organizers.
- **CoachProfile**: Specific metadata for sports coaches.
- **Sport**: Master catalog of sports (Cricket, Tennis, Football, etc.).
- **GameRule**: Data-driven rule definitions associated with sports.
- **Achievement**: Sports & global achievements definitions.
- **PlayerAchievement**: Claimed achievements by players.
