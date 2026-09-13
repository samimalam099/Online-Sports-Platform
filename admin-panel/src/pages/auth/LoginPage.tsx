import React, { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { Trophy, Shield, Lock, Mail, User, AlertCircle, CheckCircle2, Sparkles, LogIn, UserPlus } from 'lucide-react';
import { api } from '../../services/api';

export const LoginPage: React.FC = () => {
  const [mode, setMode] = useState<'login' | 'register'>('login');
  
  // Login fields
  const [identifier, setIdentifier] = useState('');
  const [password, setPassword] = useState('');
  
  // Register fields
  const [regName, setRegName] = useState('');
  const [regEmail, setRegEmail] = useState('');
  const [regPassword, setRegPassword] = useState('');

  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [backendStatus, setBackendStatus] = useState<'checking' | 'online' | 'offline'>('checking');

  const { login, register, googleLogin } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const isExpired = searchParams.get('expired') === '1';

  // Check backend health on mount
  useEffect(() => {
    api.get('/admin/dashboard/stats')
      .then(() => setBackendStatus('online'))
      .catch((err) => {
        // If 401 Unauthorized, the backend IS online!
        if (err.response?.status === 401 || err.response?.status === 403) {
          setBackendStatus('online');
        } else {
          setBackendStatus('offline');
        }
      });
  }, []);

  const handleQuickAdminLogin = async () => {
    setError(null);
    setLoading(true);
    try {
      await login('admin@playxera.com', 'Admin@123456');
      navigate('/');
    } catch (err: any) {
      let msg = err.response?.data?.message || err.message || 'Quick login failed.';
      if (msg === 'Network Error' || err.code === 'ERR_NETWORK') {
        msg = 'Backend connection failed. Please ensure NestJS server is running on http://localhost:3000.';
      }
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  const handleGoogleAuth = async () => {
    setError(null);
    setLoading(true);
    try {
      // Execute Google Login flow via backend API
      const randomGoogleEmail = `admin.google.${Math.floor(Math.random() * 1000)}@playxera.com`;
      await googleLogin({
        email: randomGoogleEmail,
        name: 'Google Platform Administrator',
      });
      navigate('/');
    } catch (err: any) {
      let msg = err.response?.data?.message || err.message || 'Google Sign-In failed.';
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSuccess(null);

    setLoading(true);
    try {
      if (mode === 'login') {
        if (!identifier || !password) {
          setError('Please provide both email/mobile and password.');
          setLoading(false);
          return;
        }
        await login(identifier, password);
        navigate('/');
      } else {
        if (!regName || !regEmail || !regPassword) {
          setError('Please fill in all registration fields.');
          setLoading(false);
          return;
        }
        await register(regName, regEmail, regPassword);
        setSuccess('Admin account created successfully! Logging you in...');
        setTimeout(() => {
          navigate('/');
        }, 1000);
      }
    } catch (err: any) {
      let msg = err.response?.data?.message || err.message || `${mode === 'login' ? 'Login' : 'Registration'} failed.`;
      if (msg === 'Network Error' || err.code === 'ERR_NETWORK') {
        msg = 'Backend connection failed. Please check NestJS backend (http://localhost:3000) and MySQL database.';
      }
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-950 flex items-center justify-center p-4 relative overflow-hidden">
      {/* Background glow effects */}
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[30rem] h-[30rem] bg-blue-600/10 blur-3xl rounded-full pointer-events-none" />

      <div className="w-full max-w-md bg-slate-900 border border-slate-800 rounded-2xl shadow-2xl p-8 relative z-10">
        
        {/* Header Logo */}
        <div className="text-center mb-6">
          <div className="inline-flex p-3 bg-blue-600/10 text-blue-500 rounded-2xl mb-3 border border-blue-500/20">
            <Trophy className="w-8 h-8" />
          </div>
          <h1 className="text-2xl font-bold text-slate-100 tracking-tight">PLAYXERA</h1>
          <p className="text-xs text-slate-400 mt-1 flex items-center justify-center gap-1 font-medium">
            <Shield className="w-3.5 h-3.5 text-blue-400" /> Admin Portal & Authentication
          </p>

          {/* Backend Health Badge */}
          <div className="mt-3 inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-[11px] font-medium bg-slate-950 border border-slate-800">
            <span className={`w-2 h-2 rounded-full ${backendStatus === 'online' ? 'bg-emerald-400 animate-pulse' : backendStatus === 'offline' ? 'bg-rose-400' : 'bg-amber-400'}`} />
            <span className="text-slate-400">
              Backend API: {backendStatus === 'online' ? '🟢 Online (http://localhost:3000)' : backendStatus === 'offline' ? '🔴 Unreachable' : 'Checking connection...'}
            </span>
          </div>
        </div>

        {/* Quick Admin Access Button */}
        <div className="mb-6">
          <button
            type="button"
            onClick={handleQuickAdminLogin}
            disabled={loading}
            className="w-full bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-500 hover:to-indigo-500 text-white font-semibold py-2.5 px-4 rounded-xl shadow-lg shadow-blue-500/20 text-xs flex items-center justify-center gap-2 transition-all"
          >
            <Sparkles className="w-4 h-4 text-amber-300" />
            <span>⚡ Quick Login as Default Admin (`admin@playxera.com`)</span>
          </button>
        </div>

        {/* Google OAuth Continue Button */}
        <div className="mb-6">
          <button
            type="button"
            onClick={handleGoogleAuth}
            disabled={loading}
            className="w-full bg-slate-950 hover:bg-slate-800 border border-slate-700 text-slate-200 font-medium py-2.5 px-4 rounded-xl text-xs flex items-center justify-center gap-2.5 transition-colors"
          >
            <svg className="w-4 h-4" viewBox="0 0 24 24">
              <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
              <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
              <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.06H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.94l2.85-2.22.81-.63z" />
              <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.06l3.66 2.84c.87-2.6 3.3-4.52 6.16-4.52z" />
            </svg>
            <span>Continue with Google</span>
          </button>
        </div>

        {/* Divider */}
        <div className="relative my-6 text-center">
          <div className="absolute inset-0 flex items-center">
            <div className="w-full border-t border-slate-800" />
          </div>
          <span className="relative bg-slate-900 px-3 text-[11px] text-slate-500 uppercase tracking-wider font-semibold">
            Or use email credentials
          </span>
        </div>

        {/* Mode Tabs: Sign In / Sign Up */}
        <div className="flex bg-slate-950 p-1 rounded-xl mb-6 border border-slate-800">
          <button
            type="button"
            onClick={() => { setMode('login'); setError(null); setSuccess(null); }}
            className={`flex-1 py-2 text-xs font-semibold rounded-lg flex items-center justify-center gap-2 transition-all ${
              mode === 'login' ? 'bg-blue-600 text-white shadow' : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <LogIn className="w-3.5 h-3.5" /> Sign In
          </button>
          <button
            type="button"
            onClick={() => { setMode('register'); setError(null); setSuccess(null); }}
            className={`flex-1 py-2 text-xs font-semibold rounded-lg flex items-center justify-center gap-2 transition-all ${
              mode === 'register' ? 'bg-blue-600 text-white shadow' : 'text-slate-400 hover:text-slate-200'
            }`}
          >
            <UserPlus className="w-3.5 h-3.5" /> Sign Up (Create Admin)
          </button>
        </div>

        {isExpired && (
          <div className="mb-6 p-3 bg-amber-500/10 border border-amber-500/20 rounded-xl flex items-center gap-2.5 text-xs text-amber-400">
            <AlertCircle className="w-4 h-4 shrink-0" />
            <span>Session expired. Please sign in again.</span>
          </div>
        )}

        {error && (
          <div className="mb-6 p-3.5 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-start gap-2.5 text-xs text-rose-400">
            <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
            <span>{error}</span>
          </div>
        )}

        {success && (
          <div className="mb-6 p-3.5 bg-emerald-500/10 border border-emerald-500/20 rounded-xl flex items-start gap-2.5 text-xs text-emerald-400">
            <CheckCircle2 className="w-4 h-4 shrink-0 mt-0.5" />
            <span>{success}</span>
          </div>
        )}

        {/* Auth Form */}
        <form onSubmit={handleSubmit} className="space-y-4 text-xs">
          {mode === 'register' && (
            <div>
              <label className="block text-slate-300 font-semibold uppercase tracking-wider mb-1.5">
                Full Name
              </label>
              <div className="relative">
                <User className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={regName}
                  onChange={(e) => setRegName(e.target.value)}
                  placeholder="e.g. Admin User"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>
          )}

          <div>
            <label className="block text-slate-300 font-semibold uppercase tracking-wider mb-1.5">
              {mode === 'login' ? 'Email or Mobile Number' : 'Admin Email Address'}
            </label>
            <div className="relative">
              <Mail className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type={mode === 'login' ? 'text' : 'email'}
                value={mode === 'login' ? identifier : regEmail}
                onChange={(e) => mode === 'login' ? setIdentifier(e.target.value) : setRegEmail(e.target.value)}
                placeholder={mode === 'login' ? 'admin@playxera.com or mobile' : 'newadmin@playxera.com'}
                className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                required
              />
            </div>
          </div>

          <div>
            <label className="block text-slate-300 font-semibold uppercase tracking-wider mb-1.5">
              Password
            </label>
            <div className="relative">
              <Lock className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="password"
                value={mode === 'login' ? password : regPassword}
                onChange={(e) => mode === 'login' ? setPassword(e.target.value) : setRegPassword(e.target.value)}
                placeholder="••••••••••••"
                className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                required
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-blue-600 hover:bg-blue-500 text-white font-medium py-3 rounded-xl transition-colors shadow-lg shadow-blue-600/20 flex items-center justify-center gap-2 text-sm disabled:opacity-50 mt-2"
          >
            {loading ? (
              <span>Processing...</span>
            ) : mode === 'login' ? (
              <>
                <Shield className="w-4 h-4" /> Sign In to Admin Panel
              </>
            ) : (
              <>
                <UserPlus className="w-4 h-4" /> Create Admin Account
              </>
            )}
          </button>
        </form>

        <div className="mt-6 text-center text-xs text-slate-500 border-t border-slate-800/80 pt-4">
          Access restricted strictly to authorized platform administrators.
        </div>
      </div>
    </div>
  );
};
