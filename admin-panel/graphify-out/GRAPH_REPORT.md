# Graph Report - C:/Users/Asus/Desktop/Online-Sports-Platform/admin-panel  (2026-12-04)

## Corpus Check
- 85 files · ~85,319 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 579 nodes · 981 edges · 61 communities (38 shown, 23 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 23 edges (avg confidence: 0.81)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Admin Pages and Components|Admin Pages and Components]]
- [[_COMMUNITY_Academy Moderation Workflow|Academy Moderation Workflow]]
- [[_COMMUNITY_Tournament API and Configuration|Tournament API and Configuration]]
- [[_COMMUNITY_Admin Authentication Lifecycle|Admin Authentication Lifecycle]]
- [[_COMMUNITY_Admin API Modules|Admin API Modules]]
- [[_COMMUNITY_Login and Session Management|Login and Session Management]]
- [[_COMMUNITY_Admin Routing and Actions|Admin Routing and Actions]]
- [[_COMMUNITY_Central Admin API|Central Admin API]]
- [[_COMMUNITY_Dashboard Analytics and Charts|Dashboard Analytics and Charts]]
- [[_COMMUNITY_Coach Management Workflow|Coach Management Workflow]]
- [[_COMMUNITY_Marketplace Product Workflow|Marketplace Product Workflow]]
- [[_COMMUNITY_Sports Domain Models|Sports Domain Models]]
- [[_COMMUNITY_Ground Moderation API|Ground Moderation API]]
- [[_COMMUNITY_Admin Wallet API|Admin Wallet API]]
- [[_COMMUNITY_Academy API Contracts|Academy API Contracts]]
- [[_COMMUNITY_Tournament Management Workflow|Tournament Management Workflow]]
- [[_COMMUNITY_Wallet Management Workflow|Wallet Management Workflow]]
- [[_COMMUNITY_Discovered Places Feature|Discovered Places Feature]]
- [[_COMMUNITY_Coach API Contracts|Coach API Contracts]]
- [[_COMMUNITY_Match API Contracts|Match API Contracts]]
- [[_COMMUNITY_Vite Local Development|Vite Local Development]]
- [[_COMMUNITY_Theme and Metric Components|Theme and Metric Components]]
- [[_COMMUNITY_Refresh Token Rotation|Refresh Token Rotation]]
- [[_COMMUNITY_Ground Management Workflow|Ground Management Workflow]]
- [[_COMMUNITY_Achievement Management|Achievement Management]]
- [[_COMMUNITY_Admin HTML and Assets|Admin HTML and Assets]]
- [[_COMMUNITY_Audit and Pagination Types|Audit and Pagination Types]]
- [[_COMMUNITY_API Environment Types|API Environment Types]]
- [[_COMMUNITY_Match Management Workflow|Match Management Workflow]]
- [[_COMMUNITY_Place Discovery Workflow|Place Discovery Workflow]]
- [[_COMMUNITY_Vite Environment Types|Vite Environment Types]]
- [[_COMMUNITY_Match Domain Types|Match Domain Types]]
- [[_COMMUNITY_CSS Build Pipeline|CSS Build Pipeline]]
- [[_COMMUNITY_Pie Chart Component|Pie Chart Component]]
- [[_COMMUNITY_Badge Component|Badge Component]]
- [[_COMMUNITY_Sports Management Workflow|Sports Management Workflow]]
- [[_COMMUNITY_Date Formatting|Date Formatting]]
- [[_COMMUNITY_Firebase Configuration|Firebase Configuration]]
- [[_COMMUNITY_Activity Chart Component|Activity Chart Component]]
- [[_COMMUNITY_API Pagination Types|API Pagination Types]]
- [[_COMMUNITY_Role Formatting|Role Formatting]]
- [[_COMMUNITY_Button Component Props|Button Component Props]]
- [[_COMMUNITY_Card Component Props|Card Component Props]]
- [[_COMMUNITY_Firebase Settings|Firebase Settings]]
- [[_COMMUNITY_Academy Service|Academy Service]]
- [[_COMMUNITY_Achievement Service|Achievement Service]]
- [[_COMMUNITY_Coach Service|Coach Service]]
- [[_COMMUNITY_Shared API Export|Shared API Export]]
- [[_COMMUNITY_Sports Service|Sports Service]]
- [[_COMMUNITY_Tournament Service|Tournament Service]]
- [[_COMMUNITY_Wallet Service|Wallet Service]]
- [[_COMMUNITY_User Statistics|User Statistics]]
- [[_COMMUNITY_User Query Filters|User Query Filters]]
- [[_COMMUNITY_Admin App Icon|Admin App Icon]]
- [[_COMMUNITY_Playxera Logo|Playxera Logo]]
- [[_COMMUNITY_Runner Logo|Runner Logo]]
- [[_COMMUNITY_Platform Logo Asset|Platform Logo Asset]]
- [[_COMMUNITY_Logo with Tagline|Logo with Tagline]]

## God Nodes (most connected - your core abstractions)
1. `Axios API Client` - 75 edges
2. `Lucide React` - 28 edges
3. `Card()` - 18 edges
4. `Badge()` - 17 edges
5. `Tournaments API` - 16 edges
6. `AppRoutes` - 14 edges
7. `React Router DOM v6` - 14 edges
8. `api` - 13 edges
9. `Button()` - 13 edges
10. `Modal()` - 13 edges

## Surprising Connections (you probably didn't know these)
- `AuthProvider` --calls--> `Initialize Admin Session`  [EXTRACTED]
  admin-panel/src/App.tsx → src/context/AuthContext.tsx
- `AuthProvider` --references--> `AuthContextType`  [EXTRACTED]
  admin-panel/src/App.tsx → src/context/AuthContext.tsx
- `Auth Context useAuth Hook` --references--> `AuthProvider`  [INFERRED]
  src/context/AuthContext.tsx → admin-panel/src/App.tsx
- `AppRoutes` --references--> `Protected Route Guard`  [EXTRACTED]
  admin-panel/src/App.tsx → src/routes/ProtectedRoute.tsx
- `AppRoutes` --references--> `Grounds List Page`  [EXTRACTED]
  admin-panel/src/App.tsx → src/pages/grounds/GroundsListPage.tsx

## Communities (61 total, 23 thin omitted)

### Community 0 - "Admin Pages and Components"
Cohesion: 0.09
Nodes (47): AcademiesListPage(), AchievementsListPage(), sportsApi, AuditLogsPage(), BookingsListPage(), CoachesListPage(), Badge(), BadgeProps (+39 more)

### Community 1 - "Academy Moderation Workflow"
Cohesion: 0.05
Nodes (51): Create Academy Handler, Delete Academy Handler, Fetch Academies, AcademiesListPage, Verify Academy Handler, Academy Map Item Projection, Create Academy API Call, Delete Academy API Call (+43 more)

### Community 2 - "Tournament API and Configuration"
Cohesion: 0.08
Nodes (36): Environment-Aware API Base URL Selection, Axios API Client, Production API Origin, Tournaments API, Add Standing Adjustment, Create Custom Tournament Fixture, Create Tournament, Delete Standing Adjustment (+28 more)

### Community 3 - "Admin Authentication Lifecycle"
Cohesion: 0.08
Nodes (22): LoginPage(), Axios Bearer Token Interceptor and Auto-Refresh, AuthContext, AuthContextType, AuthProvider(), useAuth(), AdminLayout(), Breadcrumbs() (+14 more)

### Community 4 - "Admin API Modules"
Cohesion: 0.09
Nodes (16): academiesApi, achievementsApi, authApi, RegisterPayload, api, refreshToken, token, bookingsApi (+8 more)

### Community 5 - "Login and Session Management"
Cohesion: 0.07
Nodes (30): AdminLayout, Authentication API, Get Current User, Admin Profile API Request, Log In, Log Out, Register User, GET /auth/me (+22 more)

### Community 6 - "Admin Routing and Actions"
Cohesion: 0.08
Nodes (30): Admin Service, App Component, AppRoutes, Broadcast Notification Handler, BrowserRouter, Change User Role Handler, Delete User Handler, Delete User from List Handler (+22 more)

### Community 7 - "Central Admin API"
Cohesion: 0.1
Nodes (21): Admin API, Broadcast Notification, Delete Admin User, Get Admin User by ID, Get Admin Users, Get Audit Logs, Get Dashboard Analytics, Get Dashboard Stats (+13 more)

### Community 8 - "Dashboard Analytics and Charts"
Cohesion: 0.18
Nodes (12): walletApi, BarActivityChart(), COLORS, PieDistributionChart(), MetricCard(), MetricCardProps, DashboardPage(), ReportsPage() (+4 more)

### Community 9 - "Coach Management Workflow"
Cohesion: 0.12
Nodes (19): Create Coach Handler, Fetch Coaches, Fetch Sports for Coach Form, CoachesListPage, Create Coach API Call, Get Coaches API Call, Update Coach Verification API Call, Coach Verification Handler (+11 more)

### Community 10 - "Marketplace Product Workflow"
Cohesion: 0.11
Nodes (18): Create Marketplace Product Handler, Delete Marketplace Product Handler, Fetch Marketplace Data Handler, Marketplace API, Create Marketplace Product, Delete Marketplace Product, Get Marketplace Orders, Get Marketplace Products (+10 more)

### Community 11 - "Sports Domain Models"
Cohesion: 0.15
Nodes (17): Academy, Audit Log, Coach, Game Rule, Match, Match Status, Role, Sport (+9 more)

### Community 12 - "Ground Moderation API"
Cohesion: 0.12
Nodes (16): AdminGround Interface, Grounds API, Create Ground, Delete Ground, Get Ground Verification Requests, Reject Ground, Restore Ground, POST /grounds (+8 more)

### Community 13 - "Admin Wallet API"
Cohesion: 0.15
Nodes (13): Wallet API, Adjust Wallet Balance, Get User Wallet Transactions, Get Wallet Summary, Get Wallets, Get Withdrawals, Process Withdrawal, POST /admin/wallet/adjust (+5 more)

### Community 14 - "Academy API Contracts"
Cohesion: 0.18
Nodes (11): Academies API, Create Academy, Delete Academy, Get Academies, Get Academy by ID, POST /academies, DELETE /academies/{id}, GET /admin/academies (+3 more)

### Community 15 - "Tournament Management Workflow"
Cohesion: 0.18
Nodes (11): Adjust Tournament Standings Handler, Create Tournament Handler, Create Tournament Fixture Handler, Delete Tournament Handler, Delete Tournament Fixture Handler, Fetch Tournaments Handler, Generate Tournament Fixtures Handler, Load Tournament Detail Data Handler (+3 more)

### Community 16 - "Wallet Management Workflow"
Cohesion: 0.18
Nodes (11): Adjust User Wallet Handler, Adjust Wallet Balance Handler, Adjust Wallet from User List Handler, Fetch Wallet Summary Handler, Fetch Wallets Handler, Fetch Withdrawals Handler, Load User Wallet Handler, Load Wallet History Handler (+3 more)

### Community 17 - "Discovered Places Feature"
Cohesion: 0.27
Nodes (6): adminApi, DiscoveredPlace, DiscoveredPlacesPage(), User, UserQueryParams, UserStats

### Community 18 - "Coach API Contracts"
Cohesion: 0.22
Nodes (9): Coaches API, Create Coach, Get Coach by ID, Get Coaches, POST /coaches, GET /admin/coaches/{id}, GET /admin/coaches, PATCH /admin/coaches/{id}/verify (+1 more)

### Community 19 - "Match API Contracts"
Cohesion: 0.22
Nodes (9): Matches API, Delete Match, Get Match by ID, Get Matches, DELETE /admin/matches/{id}, GET /admin/matches/{id}, GET /admin/matches, PATCH /admin/matches/{id}/status (+1 more)

### Community 20 - "Vite Local Development"
Cohesion: 0.25
Nodes (8): Local API Origin, Local Backend Origin on Port 3000, Vite Configuration, Vite Development Server, Vite Preview Server, Vite React Plugin, Vite @ Source Alias, Vite Uploads Development Proxy

### Community 21 - "Theme and Metric Components"
Cohesion: 0.33
Nodes (6): Brand Color Palette, Dark Theme Color Palette, MetricCard Component, MetricCardProps Interface, Tailwind CSS Configuration, Tailwind Source Content Globs

### Community 22 - "Refresh Token Rotation"
Cohesion: 0.33
Nodes (6): Access Token Local Storage, Authentication Token Refresh Endpoint, Expired Session Login Redirect, Refresh Token Local Storage, Bearer Token Request Interceptor, 401 Token Refresh Response Interceptor

### Community 23 - "Ground Management Workflow"
Cohesion: 0.33
Nodes (6): Fetch Grounds Handler, Grounds Service, Approve Ground Handler, Create Ground Handler, Delete Ground Handler, Reject Ground Handler

### Community 24 - "Achievement Management"
Cohesion: 0.4
Nodes (5): Achievements API, Create Achievement, Get Achievements, POST /admin/achievements, GET /admin/achievements

### Community 25 - "Admin HTML and Assets"
Cohesion: 0.4
Nodes (5): Playxera Admin Panel HTML Shell, Admin Panel App Icon, Application Entry Point (/src/main.tsx), Google Fonts Inter, Leaflet CSS 1.9.4

### Community 26 - "Audit and Pagination Types"
Cohesion: 0.5
Nodes (3): ApiResponse, AuditLog, PaginationMeta

### Community 27 - "API Environment Types"
Cohesion: 0.67
Nodes (4): ImportMetaEnv Interface, ImportMeta Interface, VITE_API_BASE_URL Environment Variable, Vite Environment Declarations

### Community 28 - "Match Management Workflow"
Cohesion: 0.5
Nodes (4): Change Match Status Handler, Delete Match Handler, Fetch Matches Handler, Matches Service

### Community 29 - "Place Discovery Workflow"
Cohesion: 0.5
Nodes (4): Approve and Convert Place Handler, Discovered Place Record, Fetch Discovered Places Handler, Nearby Places Endpoint

### Community 32 - "CSS Build Pipeline"
Cohesion: 0.67
Nodes (3): Autoprefixer PostCSS Plugin, PostCSS Configuration, Tailwind CSS PostCSS Plugin

### Community 33 - "Pie Chart Component"
Cohesion: 0.67
Nodes (3): Chart Segment Color Palette, Distribution Chart Name/Value Data, PieDistributionChart Component

### Community 34 - "Badge Component"
Cohesion: 0.67
Nodes (3): Badge Component, BadgeProps Interface, Badge Status Variants

### Community 35 - "Sports Management Workflow"
Cohesion: 0.67
Nodes (3): Create Sport Handler, Fetch Sports Data Handler, Sports Service API

### Community 36 - "Date Formatting"
Cohesion: 0.67
Nodes (3): Date Constructor, Date.toLocaleDateString, formatDate

## Knowledge Gaps
- **242 isolated node(s):** `ImportMetaEnv`, `ImportMeta`, `token`, `refreshToken`, `COLORS` (+237 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **23 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Axios API Client` connect `Tournament API and Configuration` to `Academy Moderation Workflow`, `Login and Session Management`, `Central Admin API`, `Coach Management Workflow`, `Marketplace Product Workflow`, `Ground Moderation API`, `Admin Wallet API`, `Academy API Contracts`, `Coach API Contracts`, `Match API Contracts`, `Refresh Token Rotation`, `Achievement Management`?**
  _High betweenness centrality (0.214) - this node is a cross-community bridge._
- **Why does `AuthProvider` connect `Login and Session Management` to `Admin Routing and Actions`?**
  _High betweenness centrality (0.048) - this node is a cross-community bridge._
- **What connects `ImportMetaEnv`, `ImportMeta`, `token` to the rest of the system?**
  _242 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Admin Pages and Components` be split into smaller, more focused modules?**
  _Cohesion score 0.09 - nodes in this community are weakly interconnected._
- **Should `Academy Moderation Workflow` be split into smaller, more focused modules?**
  _Cohesion score 0.05 - nodes in this community are weakly interconnected._
- **Should `Tournament API and Configuration` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._
- **Should `Admin Authentication Lifecycle` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._