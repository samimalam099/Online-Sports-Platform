import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { ProtectedRoute } from './ProtectedRoute';
import { AdminLayout } from '../layouts/AdminLayout';
import { LoginPage } from '../pages/auth/LoginPage';
import { RegisterPage } from '../pages/auth/RegisterPage';
import { DashboardPage } from '../pages/dashboard/DashboardPage';
import { UsersListPage } from '../pages/users/UsersListPage';
import { UserDetailPage } from '../pages/users/UserDetailPage';
import { SportsListPage } from '../pages/sports/SportsListPage';
import { AcademiesListPage } from '../pages/academies/AcademiesListPage';
import { CoachesListPage } from '../pages/coaches/CoachesListPage';
import { MatchesListPage } from '../pages/matches/MatchesListPage';
import { TournamentsListPage } from '../pages/tournaments/TournamentsListPage';
import { AchievementsListPage } from '../pages/achievements/AchievementsListPage';
import { BookingsListPage } from '../pages/bookings/BookingsListPage';
import { MarketplacePage } from '../pages/marketplace/MarketplacePage';
import { NotificationsPage } from '../pages/notifications/NotificationsPage';
import { ReportsPage } from '../pages/reports/ReportsPage';
import { AuditLogsPage } from '../pages/audit/AuditLogsPage';
import { SettingsPage } from '../pages/settings/SettingsPage';
import { DiscoveredPlacesPage } from '../pages/places/DiscoveredPlacesPage';
import { GroundsListPage } from '../pages/grounds/GroundsListPage';
import { WalletManagementPage } from '../pages/wallet/WalletManagementPage';

export const AppRoutes: React.FC = () => {
  return (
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
        <Route index element={<DashboardPage />} />
        <Route path="users" element={<UsersListPage />} />
        <Route path="users/:id" element={<UserDetailPage />} />
        <Route path="sports" element={<SportsListPage />} />
        <Route path="academies" element={<AcademiesListPage />} />
        <Route path="coaches" element={<CoachesListPage />} />
        <Route path="grounds" element={<GroundsListPage />} />
        <Route path="matches" element={<MatchesListPage />} />
        <Route path="tournaments" element={<TournamentsListPage />} />
        <Route path="achievements" element={<AchievementsListPage />} />
        <Route path="bookings" element={<BookingsListPage />} />
        <Route path="wallets" element={<WalletManagementPage />} />
        <Route path="discovered-places" element={<DiscoveredPlacesPage />} />
        <Route path="marketplace" element={<MarketplacePage />} />
        <Route path="notifications" element={<NotificationsPage />} />
        <Route path="reports" element={<ReportsPage />} />
        <Route path="audit" element={<AuditLogsPage />} />
        <Route path="settings" element={<SettingsPage />} />
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
};
