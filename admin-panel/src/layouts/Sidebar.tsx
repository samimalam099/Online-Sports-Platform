import React from 'react';
import { NavLink } from 'react-router-dom';
import appLogo from '../assets/app_icon.png';
import {
  LayoutDashboard,
  Users,
  Trophy,
  Building2,
  UserCheck,
  Swords,
  Award,
  CalendarCheck,
  ShoppingBag,
  Bell,
  BarChart3,
  FileText,
  Settings,
  ShieldAlert,
  MapPin,
  Landmark,
  Wallet,
} from 'lucide-react';

interface SidebarProps {
  isOpen: boolean;
  onCloseMobile: () => void;
}

export const Sidebar: React.FC<SidebarProps> = ({ isOpen, onCloseMobile }) => {
  const navSections = [
    {
      title: 'Main Menu',
      items: [
        { label: 'Dashboard', path: '/', icon: LayoutDashboard },
        { label: 'Users / Customers', path: '/users', icon: Users },
        { label: 'Wallets & Finances', path: '/wallets', icon: Wallet },
      ],
    },
    {
      title: 'Sports & Events',
      items: [
        { label: 'Sports & Rules', path: '/sports', icon: Trophy },
        { label: 'Matches', path: '/matches', icon: Swords },
        { label: 'Tournaments', path: '/tournaments', icon: Award },
        { label: 'Achievements', path: '/achievements', icon: CalendarCheck },
      ],
    },
    {
      title: 'Academies & Coaches',
      items: [
        { label: 'Academies', path: '/academies', icon: Building2 },
        { label: 'Coaches', path: '/coaches', icon: UserCheck },
        { label: 'Grounds & Turfs', path: '/grounds', icon: Landmark },
        { label: 'Google Places Discovery', path: '/discovered-places', icon: MapPin },
      ],
    },
    {
      title: 'Services & Operations',
      items: [
        { label: 'Bookings', path: '/bookings', icon: CalendarCheck },
        { label: 'Marketplace', path: '/marketplace', icon: ShoppingBag },
        { label: 'Notifications', path: '/notifications', icon: Bell },
        { label: 'Reports & Analytics', path: '/reports', icon: BarChart3 },
      ],
    },
    {
      title: 'System & Security',
      items: [
        { label: 'Audit Logs', path: '/audit', icon: FileText },
        { label: 'Settings', path: '/settings', icon: Settings },
      ],
    },
  ];

  return (
    <>
      {isOpen && (
        <div
          onClick={onCloseMobile}
          className="fixed inset-0 z-40 bg-slate-950/80 backdrop-blur-sm md:hidden"
        />
      )}

      <aside
        className={`fixed top-0 left-0 z-50 h-screen w-64 bg-slate-900 border-r border-slate-800 transition-transform duration-300 md:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        } flex flex-col`}
      >
        <div className="h-16 flex items-center gap-3 px-6 border-b border-slate-800">
          <div className="w-10 h-10 rounded-xl bg-white p-1 flex items-center justify-center shrink-0 shadow-md shadow-blue-500/10">
            <img
              src={appLogo}
              alt="Playxera Logo"
              className="w-full h-full object-contain"
            />
          </div>
          <div>
            <h1 className="font-bold text-slate-100 tracking-tight text-lg">PLAYXERA</h1>
            <p className="text-[10px] uppercase tracking-wider font-semibold text-blue-400">Admin Control Center</p>
          </div>
        </div>

        <div className="flex-1 overflow-y-auto px-4 py-4 space-y-6">
          {navSections.map((section, idx) => (
            <div key={idx}>
              <h2 className="px-3 text-[11px] font-semibold text-slate-500 uppercase tracking-wider mb-2">
                {section.title}
              </h2>
              <ul className="space-y-1">
                {section.items.map((item) => {
                  const Icon = item.icon;
                  return (
                    <li key={item.path}>
                      <NavLink
                        to={item.path}
                        onClick={onCloseMobile}
                        className={({ isActive }) =>
                          `flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors ${
                            isActive
                              ? 'bg-blue-600/10 text-blue-400 font-semibold border border-blue-500/20'
                              : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/60'
                          }`
                        }
                        end={item.path === '/'}
                      >
                        <Icon className="w-4 h-4 shrink-0" />
                        <span>{item.label}</span>
                      </NavLink>
                    </li>
                  );
                })}
              </ul>
            </div>
          ))}
        </div>

        <div className="p-4 border-t border-slate-800 bg-slate-900/50">
          <div className="flex items-center gap-2 text-xs text-slate-500">
            <ShieldAlert className="w-4 h-4 text-emerald-400" />
            <span>Playxera v1.0 • Protected API</span>
          </div>
        </div>
      </aside>
    </>
  );
};
