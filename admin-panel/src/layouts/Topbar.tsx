import React, { useState, useEffect, useRef } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import {
  Menu,
  LogOut,
  User,
  Shield,
  Search,
  ArrowRight,
  Sun,
  Moon,
} from 'lucide-react';

interface TopbarProps {
  onToggleSidebar: () => void;
}

const COMMAND_ROUTES = [
  { label: 'Dashboard Overview', path: '/', keywords: 'home stats analytics overview' },
  { label: 'Users & Players', path: '/users', keywords: 'customers accounts profiles' },
  { label: 'Wallets & Finances', path: '/wallets', keywords: 'payouts withdrawals ledger balance' },
  { label: 'Sports & Rules', path: '/sports', keywords: 'games categories' },
  { label: 'Matches', path: '/matches', keywords: 'fixtures scores' },
  { label: 'Tournaments', path: '/tournaments', keywords: 'brackets events' },
  { label: 'Achievements', path: '/achievements', keywords: 'badges rewards' },
  { label: 'Academies', path: '/academies', keywords: 'training centers verification' },
  { label: 'Coaches', path: '/coaches', keywords: 'trainers instructors' },
  { label: 'Grounds & Turfs', path: '/grounds', keywords: 'venues fields courts' },
  { label: 'Places Discovery', path: '/discovered-places', keywords: 'map places import google' },
  { label: 'Bookings', path: '/bookings', keywords: 'reservations slots' },
  { label: 'Marketplace', path: '/marketplace', keywords: 'products orders store' },
  { label: 'Notifications', path: '/notifications', keywords: 'alerts push broadcast' },
  { label: 'Reports & Analytics', path: '/reports', keywords: 'exports metrics' },
  { label: 'Audit Logs', path: '/audit', keywords: 'security history' },
  { label: 'Settings', path: '/settings', keywords: 'profile config admin' },
];

export const Topbar: React.FC<TopbarProps> = ({ onToggleSidebar }) => {
  const { user, logout } = useAuth();
  const { theme, toggleTheme } = useTheme();
  const navigate = useNavigate();

  const [showProfileMenu, setShowProfileMenu] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchOpen, setSearchOpen] = useState(false);
  const [activeIndex, setActiveIndex] = useState(0);

  const profileRef = useRef<HTMLDivElement>(null);
  const searchRef = useRef<HTMLDivElement>(null);
  const searchInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (profileRef.current && !profileRef.current.contains(e.target as Node)) {
        setShowProfileMenu(false);
      }
      if (searchRef.current && !searchRef.current.contains(e.target as Node)) {
        setSearchOpen(false);
      }
    };
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setShowProfileMenu(false);
        setSearchOpen(false);
        searchInputRef.current?.blur();
      } else if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        searchInputRef.current?.focus();
        setSearchOpen(true);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, []);

  const trimmed = searchQuery.trim().toLowerCase();
  const matchingRoutes = trimmed
    ? COMMAND_ROUTES.filter(
        (r) => r.label.toLowerCase().includes(trimmed) || r.keywords.includes(trimmed),
      ).slice(0, 6)
    : COMMAND_ROUTES.slice(0, 5);

  const totalOptions = matchingRoutes.length + (trimmed ? 1 : 0);

  const executeSelection = (idx: number) => {
    if (idx < matchingRoutes.length) {
      navigate(matchingRoutes[idx].path);
      setSearchQuery('');
      setSearchOpen(false);
      return;
    }
    if (trimmed) {
      navigate(`/users?search=${encodeURIComponent(searchQuery.trim())}`);
      setSearchOpen(false);
    }
  };

  const handleInputKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (!searchOpen) setSearchOpen(true);
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setActiveIndex((prev) => (totalOptions > 0 ? (prev + 1) % totalOptions : 0));
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setActiveIndex((prev) => (totalOptions > 0 ? (prev - 1 + totalOptions) % totalOptions : 0));
    } else if (e.key === 'Enter') {
      e.preventDefault();
      executeSelection(activeIndex);
    }
  };

  return (
    <header className="h-14 bg-shell/95 backdrop-blur-sm border-b border-line sticky top-0 z-30 px-4 md:px-7 flex items-center justify-between gap-4">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={onToggleSidebar}
          aria-label="Toggle navigation menu"
          className="p-1.5 text-ink-muted hover:text-ink-primary rounded-lg hover:bg-surface-hover md:hidden"
        >
          <Menu className="w-5 h-5" />
        </button>

        <div ref={searchRef} className="relative hidden sm:block">
          <div className="flex items-center gap-2 bg-input border border-line focus-within:border-brand focus-within:ring-1 focus-within:ring-brand/30 rounded-lg px-3 py-1.5 w-64 md:w-80 transition-colors">
            <Search className="w-3.5 h-3.5 text-ink-muted shrink-0" />
            <input
              ref={searchInputRef}
              type="text"
              value={searchQuery}
              onFocus={() => {
                setSearchOpen(true);
                setActiveIndex(0);
              }}
              onChange={(e) => {
                setSearchQuery(e.target.value);
                setSearchOpen(true);
                setActiveIndex(0);
              }}
              onKeyDown={handleInputKeyDown}
              placeholder="Jump to page or search users..."
              aria-label="Command search"
              className="bg-transparent border-none outline-none text-xs text-ink-primary placeholder:text-ink-muted w-full"
            />
            <kbd className="hidden md:inline-flex items-center px-1.5 py-0.5 text-[10px] font-mono text-ink-muted bg-surface border border-line rounded">
              Ctrl K
            </kbd>
          </div>

          {searchOpen && (
            <div className="absolute left-0 mt-1.5 w-80 bg-surface border border-line rounded-xl shadow-xl py-1.5 z-50 animate-fade-in">
              <div className="px-3 py-1 text-[10px] font-semibold uppercase tracking-wider text-ink-muted">
                {trimmed ? 'Matching Pages' : 'Quick Navigation'}
              </div>
              {matchingRoutes.map((route, idx) => (
                <button
                  key={route.path}
                  type="button"
                  onMouseEnter={() => setActiveIndex(idx)}
                  onClick={() => executeSelection(idx)}
                  className={`w-full flex items-center justify-between px-3 py-2 text-xs transition-colors text-left ${
                    activeIndex === idx
                      ? 'bg-nav-active text-nav-active-text font-medium'
                      : 'text-ink-secondary hover:bg-surface-hover'
                  }`}
                >
                  <span>{route.label}</span>
                  <ArrowRight className="w-3.5 h-3.5 opacity-60" />
                </button>
              ))}
              {trimmed && (
                <button
                  type="button"
                  onMouseEnter={() => setActiveIndex(matchingRoutes.length)}
                  onClick={() => executeSelection(matchingRoutes.length)}
                  className={`w-full flex items-center justify-between px-3 py-2 text-xs border-t border-line mt-1 pt-2 transition-colors text-left ${
                    activeIndex === matchingRoutes.length
                      ? 'bg-nav-active text-nav-active-text font-medium'
                      : 'text-accent hover:bg-surface-hover'
                  }`}
                >
                  <span>Search users for &ldquo;{searchQuery.trim()}&rdquo;</span>
                  <ArrowRight className="w-3.5 h-3.5" />
                </button>
              )}
            </div>
          )}
        </div>
      </div>

      <div className="flex items-center gap-2">
        <button
          type="button"
          onClick={toggleTheme}
          title={theme === 'light' ? 'Switch to dark theme' : 'Switch to light theme'}
          aria-label={theme === 'light' ? 'Switch to dark theme' : 'Switch to light theme'}
          className="p-2 rounded-lg text-ink-muted hover:text-ink-primary hover:bg-surface-hover border border-transparent hover:border-line transition-colors"
        >
          {theme === 'light' ? <Moon className="w-4 h-4" /> : <Sun className="w-4 h-4" />}
        </button>

        <div ref={profileRef} className="relative">
          <button
            type="button"
            onClick={() => setShowProfileMenu((v) => !v)}
            aria-expanded={showProfileMenu}
            className="flex items-center gap-2.5 px-2 py-1 rounded-lg hover:bg-surface-hover transition-colors"
          >
            <div className="w-7 h-7 rounded-full bg-brand-soft border border-brand/25 flex items-center justify-center text-brand font-semibold text-xs">
              {user?.name ? user.name.slice(0, 2).toUpperCase() : 'AD'}
            </div>
            <div className="hidden md:block text-left leading-tight">
              <div className="text-xs font-semibold text-ink-primary">{user?.name || 'Administrator'}</div>
              <div className="text-[10px] text-accent font-medium flex items-center gap-1">
                <Shield className="w-2.5 h-2.5" /> Admin
              </div>
            </div>
          </button>

          {showProfileMenu && (
            <div className="absolute right-0 mt-1.5 w-56 bg-surface border border-line rounded-xl shadow-xl py-1.5 z-50 animate-fade-in">
              <div className="px-3.5 py-2 border-b border-line">
                <div className="text-xs font-semibold text-ink-primary">{user?.name || 'Administrator'}</div>
                <div className="text-[11px] text-ink-muted truncate">{user?.email}</div>
              </div>
              <Link
                to="/settings"
                onClick={() => setShowProfileMenu(false)}
                className="flex items-center gap-2.5 px-3.5 py-2 text-xs text-ink-secondary hover:bg-surface-hover hover:text-ink-primary transition-colors"
              >
                <User className="w-3.5 h-3.5 text-ink-muted" />
                <span>Admin Settings</span>
              </Link>
              <button
                type="button"
                onClick={() => {
                  setShowProfileMenu(false);
                  logout();
                }}
                className="w-full flex items-center gap-2.5 px-3.5 py-2 text-xs text-rose-600 dark:text-rose-400 hover:bg-rose-500/10 transition-colors border-t border-line"
              >
                <LogOut className="w-3.5 h-3.5" />
                <span>Sign Out</span>
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
};
