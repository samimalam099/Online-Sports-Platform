# Playxera RBAC Security & Permission Matrix

**System Security Level:** Enterprise Grade  
**Enforcement Points:** NestJS `@Roles()` Guards & Flutter `unauthorizedRoleRedirect()` Route Guards  

---

## 👥 Role Definitions & Permission Scope

| Role Token | Display Name | Core Purpose & Scope | Route Boundary |
| :--- | :--- | :--- | :--- |
| `PLAYER` | Player | Book grounds, join academies, browse sports feed, marketplace checkout | `/home`, `/sports`, `/grounds`, `/marketplace` |
| `CAPTAIN` | Team Captain | Manage team rosters, challenge opposing squads, register for tournaments | `/home`, `/teams`, `/tournaments` |
| `COACH` | Coach | Offer 1-on-1 coaching sessions, track student attendance, manage rates | `/coach-dashboard`, `/coach/*` |
| `ACADEMY_OWNER` | Academy Owner | Manage sports academy, training batches, coaches & student admissions | `/academy-dashboard`, `/academy/*` |
| `GROUND_OWNER` | Ground Owner | List indoor/outdoor courts, set peak/weekend pricing, manage slots | `/dashboard/ground-owner`, `/grounds/*` |
| `ORGANIZER` | Tournament Organizer | Host tournaments, draw brackets, review team entries, manage live scores | `/organizer/dashboard`, `/organizer/*` |
| `SELLER` | Equipment Seller | List sports merchandise, track stock inventory, process customer orders | `/dashboard/seller`, `/seller/*` |
| `ADMIN` | Administrator | Platform administration, verification queues, user moderation, audit logs | `/admin`, `/admin/*` |

---

## 🔒 Permission Matrix Table

| Endpoint Category / Feature | PLAYER | CAPTAIN | COACH | ACADEMY_OWNER | GROUND_OWNER | ORGANIZER | SELLER | ADMIN |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Ground Slot Booking** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Ground Slot Creation & Pricing** | ❌ | ❌ | ❌ | ❌ | ✅ (Owned) | ❌ | ❌ | ✅ |
| **Academy Batch Management** | ❌ | ❌ | ❌ | ✅ (Owned) | ❌ | ❌ | ❌ | ✅ |
| **Tournament Creation & Fixtures**| ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (Owned) | ❌ | ✅ |
| **Marketplace Product Listing** | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ (Owned) | ✅ |
| **Ground & Venue Verification** | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| **User Moderation (Suspend/Ban)** | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| **System Audit Logs Access** | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |

---

## 🛡️ Security Enforcement Mechanisms
1. **Server-Side Validation:** NestJS controllers validate `currentUserId` and user role against JWT payload.
2. **Resource Ownership Verification:** Users can only modify resources where `ownerId == currentUserId`.
3. **Route Protection:** Flutter `GoRouter` prevents unauthorized cross-role view access.
