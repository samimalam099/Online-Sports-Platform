# Playxera Backend API — Production-Ready Foundation (playxera_db)

This is the NestJS backend foundation for the **Playxera** Online Sports Platform.

Architecture:
```text
Flutter App
     ↓
NestJS REST API (/api/v1)
     ↓
Prisma ORM
     ↓
MySQL Database (playxera_db)
```

## 1. Requirements

- **Node.js**: v18+
- **npm**: v9+
- **MySQL Database**: v8.0+ running on port 3306 (Database Name: `playxera_db`)

---

## 2. Environment Setup

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Configure mandatory environment parameters:

```env
NODE_ENV=development
PORT=3000

DATABASE_URL="mysql://root:YOUR_PASSWORD@localhost:3306/playxera_db"

JWT_ACCESS_SECRET="your_secure_jwt_access_secret_key_here"
JWT_REFRESH_SECRET="your_secure_jwt_refresh_secret_key_here"

JWT_ACCESS_EXPIRES_IN="15m"
JWT_REFRESH_EXPIRES_IN="7d"
```

---

## 3. Installing Dependencies

Inside the `backend/` directory:

```bash
npm install
```

---

## 4. Database Setup & Prisma Migration

1. Ensure MySQL is running on port `3306` and database `playxera_db` exists (or user has permission to create it).
2. Validate Prisma schema:

```bash
npx prisma validate
```

3. Generate Prisma Client:

```bash
npx prisma generate
```

4. Run database migrations:

```bash
npx prisma migrate dev --name init
```

5. Seed initial platform sports, game rules, and achievements:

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

### Running Unit Tests

```bash
npm test
```

---

## 6. API Documentation & Health Check

### OpenAPI / Swagger Documentation
Interactive API docs are available at:
`http://localhost:3000/api/docs`

### Health Check API
To verify server health and live MySQL connectivity:
```http
GET http://localhost:3000/api/v1/health
```

---

## 7. Database & System Architecture

- **Auth & User Management**: User, RefreshSession, PlayerProfile, OrganizerProfile, CoachProfile. Roles: `PLAYER`, `ORGANIZER`, `COACH`, `ADMIN`.
- **Sports Catalog**: Sport, GameRule, PlayerStatistic, Achievement, PlayerAchievement.
- **Player, Team & Match Management**: Team, TeamMember, Match, MatchRegistration, MatchTeam, MatchPlayer.
- **Tournament Management & Fixtures**: Tournament, TournamentRegistration, TournamentGroup, TournamentGroupTeam. Supports Round Robin, Group Stage, and Knockout fixture engines.
- **Academy & Coach Management**: Academy, AcademySport, AcademyMembership, AcademySession, AcademyCoach, CoachAvailability.
