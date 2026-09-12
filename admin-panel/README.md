# Playxera Admin Panel

A modern, responsive, SaaS-style Admin Control Dashboard for the **Playxera Online Sports Platform**.

## Tech Stack
- **Framework**: React 18 + Vite
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Routing**: React Router DOM v6
- **HTTP Client**: Axios (with Bearer Token Interceptor & Auto-Refresh)
- **Charts**: Recharts
- **Icons**: Lucide React

---

## Local Development Setup

1. **Install Dependencies**:
   ```bash
   cd admin-panel
   npm install
   ```

2. **Configure Environment Variables**:
   Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
   Default content:
   ```env
   VITE_API_BASE_URL=http://localhost:3000/api/v1
   ```

3. **Start Development Server**:
   ```bash
   npm run dev
   ```
   Open `http://localhost:5173` in your browser.

4. **Production Build**:
   ```bash
   npm run build
   ```

---

## Admin Authentication

- Only users with `role: "ADMIN"` are permitted to sign in to the Admin Panel.
- Authentication is enforced via NestJS JWT REST APIs (`/auth/login`, `/auth/me`, `/auth/refresh`).
- Token rotation handles session refreshes automatically.
