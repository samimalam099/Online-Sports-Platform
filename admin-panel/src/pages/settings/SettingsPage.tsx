import React from 'react';
import { useAuth } from '../../context/AuthContext';
import { useTheme } from '../../context/ThemeContext';
import { PageHeader } from '../../components/common/PageHeader';
import { Card } from '../../components/common/Card';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Button } from '../../components/common/Button';
import { Shield, Database, Server, Sun, Moon } from 'lucide-react';

export const SettingsPage: React.FC = () => {
  const { user } = useAuth();
  const { theme, setTheme } = useTheme();

  return (
    <div className="space-y-4">
      <PageHeader
        title="Settings"
        subtitle="Administrator account profile, appearance preferences, and API environment."
      />

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <Card title="Active Administrator">
          <div className="space-y-3 text-xs">
            <div>
              <span className="text-ink-muted block">Name</span>
              <span className="font-semibold text-ink-primary">{user?.name || 'Administrator'}</span>
            </div>
            <div>
              <span className="text-ink-muted block">Email Address</span>
              <span className="font-semibold text-ink-primary">{user?.email || '—'}</span>
            </div>
            <div>
              <span className="text-ink-muted block mb-1">Assigned Role</span>
              <StatusBadge status={user?.role || 'ADMIN'} />
            </div>
          </div>
        </Card>

        <Card title="Appearance & Theme">
          <div className="space-y-3 text-xs">
            <p className="text-ink-muted">
              Choose your preferred interface theme. Your preference is saved locally across sessions.
            </p>
            <div className="flex items-center gap-2">
              <Button
                variant={theme === 'light' ? 'primary' : 'outline'}
                size="sm"
                onClick={() => setTheme('light')}
                className="gap-1.5"
              >
                <Sun className="w-3.5 h-3.5" /> Light Theme
              </Button>
              <Button
                variant={theme === 'dark' ? 'primary' : 'outline'}
                size="sm"
                onClick={() => setTheme('dark')}
                className="gap-1.5"
              >
                <Moon className="w-3.5 h-3.5" /> Enterprise Dark
              </Button>
            </div>
          </div>
        </Card>

        <Card title="Environment & API Health" className="md:col-span-2">
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
            <div className="flex items-center justify-between sm:flex-col sm:items-start gap-1.5 p-3 rounded-lg bg-surface-subtle/50 border border-line">
              <span className="text-ink-muted flex items-center gap-1.5">
                <Server className="w-3.5 h-3.5 text-accent" /> API Base URL
              </span>
              <span className="font-mono text-ink-primary truncate max-w-full">
                {import.meta.env.VITE_API_BASE_URL || 'http://localhost:3000/api/v1'}
              </span>
            </div>
            <div className="flex items-center justify-between sm:flex-col sm:items-start gap-1.5 p-3 rounded-lg bg-surface-subtle/50 border border-line">
              <span className="text-ink-muted flex items-center gap-1.5">
                <Database className="w-3.5 h-3.5 text-brand" /> Database Engine
              </span>
              <StatusBadge status="ACTIVE" label="MySQL (playxera_db)" />
            </div>
            <div className="flex items-center justify-between sm:flex-col sm:items-start gap-1.5 p-3 rounded-lg bg-surface-subtle/50 border border-line">
              <span className="text-ink-muted flex items-center gap-1.5">
                <Shield className="w-3.5 h-3.5 text-accent" /> Security Protocol
              </span>
              <StatusBadge status="COACH" label="JWT Bearer + Rotation" />
            </div>
          </div>
        </Card>
      </div>
    </div>
  );
};
