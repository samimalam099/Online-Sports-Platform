import React, { Suspense, lazy } from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { ProtectedRoute } from './ProtectedRoute';
import { AdminLayout } from '../layouts/AdminLayout';
import { Skeleton } from '../components/common/Skeleton';

const LoginPage = lazy(() => import('../pages/auth/LoginPage').then((m) => ({ default: m.LoginPage })));
const RegisterPage = lazy(() => import('../pages/auth/RegisterPage').then((m) => ({ default: m.RegisterPage })));
const DashboardPage = lazy(() => import('../pages/dashboard/DashboardPage').then((m) => ({ default: m.DashboardPage })));
const UsersListPage = lazy(() => import('../pages/users/UsersListPage').then((m) => ({ default: m.UsersListPage })));
const UserDetailPage = lazy(() => import('../pages/users/UserDetailPage').then((m) => ({ default: m.UserDetailPage })));
const SportsListPage = lazy(() => import('../pages/sports/SportsListPage').then((m) => ({ default: m.SportsListPage })));
const AcademiesListPage = lazy(() => import('../pages/academies/AcademiesListPage').then((m) => ({ default: m.AcademiesListPage })));
const CoachesListPage = lazy(() => import('../pages/coaches/CoachesListPage').then((m) => ({ default: m.CoachesListPage })));
const GroundsListPage = lazy(() => import('../pages/grounds/GroundsListPage').then((m) => ({ default: m.GroundsListPage })));
const MatchesListPage = lazy(() => import('../pages/matches/MatchesListPage').then((m) => ({ default: m.MatchesListPage })));
const TournamentsListPage = lazy(() => import('../pages/tournaments/TournamentsListPage').then((m) => ({ default: m.TournamentsListPage })));
const AchievementsListPage = lazy(() => import('../pages/achievements/AchievementsListPage').then((m) => ({ default: m.AchievementsListPage })));
const BookingsListPage = lazy(() => import('../pages/bookings/BookingsListPage').then((m) => ({ default: m.BookingsListPage })));
const WalletManagementPage = lazy(() => import('../pages/wallet/WalletManagementPage').then((m) => ({ default: m.WalletManagementPage })));
const DiscoveredPlacesPage = lazy(() => import('../pages/places/DiscoveredPlacesPage').then((m) => ({ default: m.DiscoveredPlacesPage })));
const MarketplacePage = lazy(() => import('../pages/marketplace/MarketplacePage').then((m) => ({ default: m.MarketplacePage })));
const NotificationsPage = lazy(() => import('../pages/notifications/NotificationsPage').then((m) => ({ default: m.NotificationsPage })));
const ReportsPage = lazy(() => import('../pages/reports/ReportsPage').then((m) => ({ default: m.ReportsPage })));
const AuditLogsPage = lazy(() => import('../pages/audit/AuditLogsPage').then((m) => ({ default: m.AuditLogsPage })));
const SettingsPage = lazy(() => import('../pages/settings/SettingsPage').then((m) => ({ default: m.SettingsPage })));

const RouteFallback: React.FC = () => (
  <div className="space-y-4 py-2">
    <Skeleton className="h-8 w-56" />
    <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
      <Skeleton className="h-20 w-full rounded-xl" />
      <Skeleton className="h-20 w-full rounded-xl" />
      <Skeleton className="h-20 w-full rounded-xl" />
      <Skeleton className="h-20 w-full rounded-xl" />
    </div>
    <Skeleton className="h-72 w-full rounded-xl" />
  </div>
);

export const AppRoutes: React.FC = () => {
  return (
    <Suspense fallback={<div className="min-h-screen bg-canvas p-6"><RouteFallback /></div>}>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route path="/register" element={<RegisterPage />} />
        <Route path="/signup" element={<RegisterPage />} />

        <Route
          path="/"
          element={
            <ProtectedRoute>
              <AdminLayout />
            </ProtectedRoute>
          }
        >
          <Route index element={<Suspense fallback={<RouteFallback />}><DashboardPage /></Suspense>} />
          <Route path="users" element={<Suspense fallback={<RouteFallback />}><UsersListPage /></Suspense>} />
          <Route path="users/:id" element={<Suspense fallback={<RouteFallback />}><UserDetailPage /></Suspense>} />
          <Route path="sports" element={<Suspense fallback={<RouteFallback />}><SportsListPage /></Suspense>} />
          <Route path="academies" element={<Suspense fallback={<RouteFallback />}><AcademiesListPage /></Suspense>} />
          <Route path="coaches" element={<Suspense fallback={<RouteFallback />}><CoachesListPage /></Suspense>} />
          <Route path="grounds" element={<Suspense fallback={<RouteFallback />}><GroundsListPage /></Suspense>} />
          <Route path="matches" element={<Suspense fallback={<RouteFallback />}><MatchesListPage /></Suspense>} />
          <Route path="tournaments" element={<Suspense fallback={<RouteFallback />}><TournamentsListPage /></Suspense>} />
          <Route path="achievements" element={<Suspense fallback={<RouteFallback />}><AchievementsListPage /></Suspense>} />
          <Route path="bookings" element={<Suspense fallback={<RouteFallback />}><BookingsListPage /></Suspense>} />
          <Route path="wallets" element={<Suspense fallback={<RouteFallback />}><WalletManagementPage /></Suspense>} />
          <Route path="discovered-places" element={<Suspense fallback={<RouteFallback />}><DiscoveredPlacesPage /></Suspense>} />
          <Route path="marketplace" element={<Suspense fallback={<RouteFallback />}><MarketplacePage /></Suspense>} />
          <Route path="notifications" element={<Suspense fallback={<RouteFallback />}><NotificationsPage /></Suspense>} />
          <Route path="reports" element={<Suspense fallback={<RouteFallback />}><ReportsPage /></Suspense>} />
          <Route path="audit" element={<Suspense fallback={<RouteFallback />}><AuditLogsPage /></Suspense>} />
          <Route path="settings" element={<Suspense fallback={<RouteFallback />}><SettingsPage /></Suspense>} />
        </Route>

        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </Suspense>
  );
};
