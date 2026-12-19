import React, { useState } from 'react';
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
  ShieldCheck,
  MapPin,
  Landmark,
  Wallet,
  Star,
  PanelLeftClose,
  PanelLeftOpen,
  ChevronDown,
} from 'lucide-react';

interface SidebarProps {
  isOpen: boolean;
  isCollapsed?: boolean;
  onToggleCollapse?: () => void;
  onCloseMobile: () => void;
}

const NAV_SECTIONS = [
  {
    id: 'core',
    title: 'Core',
    items: [
      { label: 'Dashboard', path: '/', icon: LayoutDashboard },
      { label: 'Users', path: '/users', icon: Users },
      { label: 'Wallets & Finances', path: '/wallets', icon: Wallet },
    ],
  },
  {
    id: 'sports',
    title: 'Sports & Events',
    items: [
      { label: 'Sports & Rules', path: '/sports', icon: Trophy },
      { label: 'Matches', path: '/matches', icon: Swords },
      { label: 'Tournaments', path: '/tournaments', icon: Award },
      { label: 'Achievements', path: '/achievements', icon: Star },
    ],
  },
  {
    id: 'venues',
    title: 'Venues & Coaching',
    items: [
      { label: 'Academies', path: '/academies', icon: Building2 },
      { label: 'Coaches', path: '/coaches', icon: UserCheck },
      { label: 'Grounds & Turfs', path: '/grounds', icon: Landmark },
      { label: 'Places Discovery', path: '/discovered-places', icon: MapPin },
    ],
  },
  {
    id: 'operations',
    title: 'Operations',
    items: [
      { label: 'Bookings', path: '/bookings', icon: CalendarCheck },
      { label: 'Marketplace', path: '/marketplace', icon: ShoppingBag },
      { label: 'Notifications', path: '/notifications', icon: Bell },
      { label: 'Reports', path: '/reports', icon: BarChart3 },
    ],
  },
  {
    id: 'system',
    title: 'System',
    items: [
      { label: 'Audit Logs', path: '/audit', icon: FileText },
      { label: 'Settings', path: '/settings', icon: Settings },
    ],
  },
];

export const Sidebar: React.FC<SidebarProps> = ({
  isOpen,
  isCollapsed = false,
  onToggleCollapse,
  onCloseMobile,
}) => {
  const [collapsedGroups, setCollapsedGroups] = useState<Record<string, boolean>>(() => {
    try {
      const saved = localStorage.getItem('playxera_nav_groups');
      return saved ? JSON.parse(saved) : {};
    } catch {
      return {};
    }
  });

  const toggleGroup = (id: string) => {
    setCollapsedGroups((prev) => {
      const next = { ...prev, [id]: !prev[id] };
      try {
        localStorage.setItem('playxera_nav_groups', JSON.stringify(next));
      } catch {
        // ignore storage errors
      }
      return next;
    });
  };

  return (
    <>
      {isOpen && (
        <div
          onClick={onCloseMobile}
          className="fixed inset-0 z-40 bg-black/40 backdrop-blur-xs md:hidden"
        />
      )}

      <aside
        aria-label="Primary Navigation"
        className={`fixed top-0 left-0 z-50 h-screen bg-shell border-r border-line transition-all duration-200 md:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        } ${isCollapsed ? 'md:w-16 w-60' : 'w-60'} flex flex-col`}
      >
        {/* Brand Header */}
        <div
          className={`h-14 flex items-center border-b border-line shrink-0 ${
            isCollapsed ? 'justify-center px-2' : 'justify-between px-3.5'
          }`}
        >
          <div className="flex items-center gap-2.5 min-w-0">
            <div className="w-8 h-8 rounded-lg bg-brand-soft/60 border border-brand/20 p-1 flex items-center justify-center shrink-0">
              <img
                src={appLogo}
                alt="PlayXera"
                className="w-full h-full object-contain"
              />
            </div>
            {!isCollapsed && (
              <div className="min-w-0 leading-tight">
                <div className="font-bold text-ink-primary tracking-tight text-sm truncate">PLAYXERA</div>
                <div className="text-[10px] font-medium text-brand truncate">Operations Console</div>
              </div>
            )}
          </div>
          {onToggleCollapse && !isCollapsed && (
            <button
              type="button"
              onClick={onToggleCollapse}
              title="Collapse sidebar"
              aria-label="Collapse sidebar"
              className="hidden md:flex p-1.5 rounded-md text-ink-muted hover:text-ink-primary hover:bg-surface-hover transition-colors shrink-0"
            >
              <PanelLeftClose className="w-4 h-4" />
            </button>
          )}
        </div>

        {onToggleCollapse && isCollapsed && (
          <div className="hidden md:flex justify-center py-2 border-b border-line-subtle">
            <button
              type="button"
              onClick={onToggleCollapse}
              title="Expand sidebar"
              aria-label="Expand sidebar"
              className="p-1.5 rounded-md text-ink-muted hover:text-ink-primary hover:bg-surface-hover transition-colors"
            >
              <PanelLeftOpen className="w-4 h-4" />
            </button>
          </div>
        )}

        {/* Navigation Groups */}
        <nav className="flex-1 overflow-y-auto px-2.5 py-3 space-y-4">
          {NAV_SECTIONS.map((section) => {
            const isGroupCollapsed = !isCollapsed && !!collapsedGroups[section.id];
            return (
              <div key={section.id}>
                {!isCollapsed && (
                  <button
                    type="button"
                    onClick={() => toggleGroup(section.id)}
                    aria-expanded={!isGroupCollapsed}
                    className="w-full flex items-center justify-between px-2.5 py-1 text-[11px] font-semibold text-ink-muted hover:text-ink-secondary uppercase tracking-wider mb-1 transition-colors"
                  >
                    <span>{section.title}</span>
                    <ChevronDown
                      className={`w-3 h-3 transition-transform duration-150 ${
                        isGroupCollapsed ? '-rotate-90' : ''
                      }`}
                    />
                  </button>
                )}

                {!isGroupCollapsed && (
                  <ul className="space-y-0.5">
                    {section.items.map((item) => {
                      const Icon = item.icon;
                      return (
                        <li key={item.path}>
                          <NavLink
                            to={item.path}
                            onClick={onCloseMobile}
                            title={isCollapsed ? item.label : undefined}
                            end={item.path === '/'}
                            className={({ isActive }) =>
                              `flex items-center ${
                                isCollapsed ? 'md:justify-center px-2' : 'gap-2.5 px-2.5'
                              } py-2 rounded-lg text-[13px] font-medium transition-colors ${
                                isActive
                                  ? 'bg-nav-active text-nav-active-text font-semibold'
                                  : 'text-ink-secondary hover:text-ink-primary hover:bg-surface-hover'
                              }`
                            }
                          >
                            <Icon className="w-4 h-4 shrink-0" />
                            <span className={isCollapsed ? 'md:hidden truncate' : 'truncate'}>
                              {item.label}
                            </span>
                          </NavLink>
                        </li>
                      );
                    })}
                  </ul>
                )}
              </div>
            );
          })}
        </nav>

        {/* Footer */}
        <div className="px-3 py-2.5 border-t border-line bg-shell shrink-0">
          <div className={`flex items-center gap-2 text-[11px] text-ink-muted ${isCollapsed ? 'md:justify-center' : ''}`}>
            <ShieldCheck className="w-3.5 h-3.5 text-brand shrink-0" />
            {!isCollapsed && <span className="truncate">PlayXera Admin • Secure</span>}
          </div>
        </div>
      </aside>
    </>
  );
};
