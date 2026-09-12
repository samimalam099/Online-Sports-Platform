import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import { AdminLayout } from './components/layout/AdminLayout';
import { LoginPage } from './pages/login/LoginPage';
import { DashboardPage } from './pages/dashboard/DashboardPage';
import { UsersListPage } from './pages/users/UsersListPage';
import { UserDetailPage } from './pages/users/UserDetailPage';
import { SportsListPage } from './pages/sports/SportsListPage';
import { AcademiesListPage } from './pages/academies/AcademiesListPage';
import { CoachesListPage } from './pages/coaches/CoachesListPage';
import { MatchesListPage } from './pages/matches/MatchesListPage';
import { TournamentsListPage } from './pages/tournaments/TournamentsListPage';
import { AchievementsListPage } from './pages/achievements/AchievementsListPage';
import { BookingsListPage } from './pages/bookings/BookingsListPage';
import { MarketplacePage } from './pages/marketplace/MarketplacePage';
import { NotificationsPage } from './pages/notifications/NotificationsPage';
import { ReportsPage } from './pages/reports/ReportsPage';
import { AuditLogsPage } from './pages/audit/AuditLogsPage';
import { SettingsPage } from './pages/settings/SettingsPage';

const ProtectedRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user, token, isLoading } = useAuth();

  if (isLoading) {
    return (
      <div className="min-h-screen bg-slate-950 flex items-center justify-center text-xs text-slate-400">
        Authenticating session...
      </div>
    );
  }

  if (!token || !user || user.role !== 'ADMIN') {
    return <Navigate to="/login" replace />;
  }

  return <>{children}</>;
};

export const App: React.FC = () => {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />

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
            <Route path="matches" element={<MatchesListPage />} />
            <Route path="tournaments" element={<TournamentsListPage />} />
            <Route path="achievements" element={<AchievementsListPage />} />
            <Route path="bookings" element={<BookingsListPage />} />
            <Route path="marketplace" element={<MarketplacePage />} />
            <Route path="notifications" element={<NotificationsPage />} />
            <Route path="reports" element={<ReportsPage />} />
            <Route path="audit" element={<AuditLogsPage />} />
            <Route path="settings" element={<SettingsPage />} />
          </Route>

          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
};
