import React from 'react';
import { useAuth } from '../../context/AuthContext';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Shield, Key, Database, Server } from 'lucide-react';

export const SettingsPage: React.FC = () => {
  const { user } = useAuth();

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-slate-100">Admin Settings & Configuration</h2>
        <p className="text-xs text-slate-400 mt-1">Platform telemetry and administrator account profile.</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <Card title="Active Administrator Account">
          <div className="space-y-3 text-xs">
            <div>
              <span className="text-slate-500 block">Name</span>
              <span className="font-semibold text-slate-100">{user?.name}</span>
            </div>
            <div>
              <span className="text-slate-500 block">Email Address</span>
              <span className="font-semibold text-slate-100">{user?.email}</span>
            </div>
            <div>
              <span className="text-slate-500 block">Assigned Role</span>
              <Badge variant="danger">{user?.role}</Badge>
            </div>
          </div>
        </Card>

        <Card title="Environment & API Health">
          <div className="space-y-3 text-xs">
            <div className="flex items-center justify-between border-b border-slate-800 pb-2">
              <span className="text-slate-400 flex items-center gap-2">
                <Server className="w-4 h-4 text-blue-400" /> API Base URL
              </span>
              <span className="font-mono text-slate-200">{import.meta.env.VITE_API_BASE_URL || 'http://localhost:3000/api/v1'}</span>
            </div>
            <div className="flex items-center justify-between border-b border-slate-800 pb-2">
              <span className="text-slate-400 flex items-center gap-2">
                <Database className="w-4 h-4 text-emerald-400" /> Database Engine
              </span>
              <Badge variant="success">MySQL (playxera_db)</Badge>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-slate-400 flex items-center gap-2">
                <Shield className="w-4 h-4 text-purple-400" /> Security Protocol
              </span>
              <Badge variant="info">JWT Bearer + Token Rotation</Badge>
            </div>
          </div>
        </Card>
      </div>
    </div>
  );
};
