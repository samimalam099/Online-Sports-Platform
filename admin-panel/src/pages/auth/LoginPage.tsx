import React, { useState } from 'react';
import { useNavigate, useSearchParams, Link } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { useTheme } from '../../context/ThemeContext';
import { Shield, Lock, Mail, AlertCircle, Smartphone, KeyRound, Sun, Moon } from 'lucide-react';
import appLogo from '../../assets/app_icon.png';

export const LoginPage: React.FC = () => {
  const [authMode, setAuthMode] = useState<'password' | 'otp'>('password');
  const [identifier, setIdentifier] = useState('');
  const [password, setPassword] = useState('');
  const [phone, setPhone] = useState('');
  const [otp, setOtp] = useState('');
  const [otpSent, setOtpSent] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const { login, sendOtp, verifyOtp } = useAuth();
  const { theme, toggleTheme } = useTheme();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const isExpired = searchParams.get('expired') === '1';

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (!identifier.trim()) {
      setError('Email Address or Mobile Number is required.');
      return;
    }

    if (!password) {
      setError('Password is required.');
      return;
    }

    if (identifier.includes('@') && !/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/.test(identifier.trim())) {
      setError('Please enter a valid Email Address (e.g. name@gmail.com).');
      return;
    }

    setLoading(true);
    try {
      await login(identifier, password);
      navigate('/');
    } catch (err: any) {
      let msg = err.response?.data?.message || err.message || 'Login failed. Please check credentials.';
      if (msg === 'Network Error' || err.code === 'ERR_NETWORK') {
        msg = 'Backend connection failed. Please ensure NestJS backend (http://localhost:3000) and MySQL server are active.';
      }
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  const handleSendOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const digits = phone.replace(/\D/g, '');
    if (digits.length < 10) {
      setError('Please enter a valid 10-digit admin mobile number.');
      return;
    }
    setLoading(true);
    try {
      await sendOtp(digits.slice(-10));
      setOtpSent(true);
    } catch (err: any) {
      const msg = err.response?.data?.message || err.message || 'Failed to send OTP.';
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const digits = phone.replace(/\D/g, '');
    if (otp.trim().length !== 6) {
      setError('Please enter the 6-digit OTP.');
      return;
    }
    setLoading(true);
    try {
      await verifyOtp(digits.slice(-10), otp.trim());
      navigate('/');
    } catch (err: any) {
      const msg = err.response?.data?.message || err.message || 'Invalid or expired OTP.';
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-canvas flex items-center justify-center p-4 relative overflow-hidden">
      <button
        type="button"
        onClick={toggleTheme}
        aria-label={theme === 'light' ? 'Switch to dark theme' : 'Switch to light theme'}
        title={theme === 'light' ? 'Switch to dark theme' : 'Switch to light theme'}
        className="fixed top-4 right-4 z-20 p-2 rounded-lg bg-surface border border-line text-ink-muted hover:text-ink-primary hover:bg-surface-hover transition-colors shadow-sm"
      >
        {theme === 'light' ? <Moon className="w-4 h-4" /> : <Sun className="w-4 h-4" />}
      </button>
      <div className="w-full max-w-md bg-surface border border-line rounded-2xl shadow-2xl p-8 relative z-10">
        <div className="text-center mb-8">
          <div className="inline-flex p-2.5 bg-surface rounded-2xl mb-3 shadow-lg shadow-blue-500/10 border border-line-strong/30">
            <img src={appLogo} alt="Playxera Logo" className="w-10 h-10 object-contain" />
          </div>
          <h1 className="text-2xl font-bold text-ink-primary tracking-tight">PLAYXERA</h1>
          <p className="text-xs text-ink-muted mt-1 flex items-center justify-center gap-1 font-medium">
            <Shield className="w-3.5 h-3.5 text-brand" /> Secure Admin Portal
          </p>
        </div>

        {isExpired && (
          <div className="mb-6 p-3 bg-amber-500/10 border border-amber-500/20 rounded-xl flex items-center gap-2.5 text-xs text-amber-600">
            <AlertCircle className="w-4 h-4 shrink-0" />
            <span>Session expired. Please sign in again with admin credentials.</span>
          </div>
        )}

        {error && (
          <div className="mb-6 p-3.5 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-start gap-2.5 text-xs text-rose-600">
            <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
            <span>{error}</span>
          </div>
        )}

        <div className="grid grid-cols-2 gap-2 p-1 bg-canvas border border-line rounded-xl mb-6">
          <button
            type="button"
            onClick={() => {
              setAuthMode('password');
              setError(null);
            }}
            className={`py-2 text-xs font-semibold rounded-lg transition-colors ${
              authMode === 'password'
                ? 'bg-brand text-white shadow'
                : 'text-ink-muted hover:text-ink-primary'
            }`}
          >
            Email / Password
          </button>
          <button
            type="button"
            onClick={() => {
              setAuthMode('otp');
              setError(null);
            }}
            className={`py-2 text-xs font-semibold rounded-lg transition-colors ${
              authMode === 'otp'
                ? 'bg-brand text-white shadow'
                : 'text-ink-muted hover:text-ink-primary'
            }`}
          >
            Mobile OTP
          </button>
        </div>

        {authMode === 'password' ? (
        <form onSubmit={handleSubmit} className="space-y-5">
          <div>
            <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-2">
              Email or Mobile Number
            </label>
            <div className="relative">
              <Mail className="w-4 h-4 text-ink-muted absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={identifier}
                onChange={(e) => setIdentifier(e.target.value)}
                placeholder="admin@playxera.com or mobile"
                className="w-full bg-canvas border border-line rounded-xl py-2.5 pl-10 pr-4 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-brand transition-colors"
                required
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-2">
              Password
            </label>
            <div className="relative">
              <Lock className="w-4 h-4 text-ink-muted absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="••••••••••••"
                className="w-full bg-canvas border border-line rounded-xl py-2.5 pl-10 pr-4 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-brand transition-colors"
                required
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-brand hover:bg-brand-hover text-white font-medium py-3 rounded-xl transition-colors shadow-lg shadow-blue-600/20 flex items-center justify-center gap-2 text-sm disabled:opacity-50"
          >
            {loading ? (
              <span>Authenticating...</span>
            ) : (
              <>
                <Shield className="w-4 h-4" /> Sign In to Admin Panel
              </>
            )}
          </button>
        </form>
        ) : (
        <form onSubmit={otpSent ? handleVerifyOtp : handleSendOtp} className="space-y-5">
          <div>
            <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-2">
              Admin Mobile Number
            </label>
            <div className="relative">
              <Smartphone className="w-4 h-4 text-ink-muted absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="tel"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                placeholder="Enter 10-digit mobile number"
                disabled={otpSent}
                className="w-full bg-canvas border border-line rounded-xl py-2.5 pl-10 pr-4 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-brand transition-colors disabled:opacity-60"
                required
              />
            </div>
          </div>

          {otpSent && (
            <div>
              <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-2">
                6-Digit SMS OTP
              </label>
              <div className="relative">
                <KeyRound className="w-4 h-4 text-ink-muted absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  inputMode="numeric"
                  maxLength={6}
                  value={otp}
                  onChange={(e) => setOtp(e.target.value.replace(/\D/g, ''))}
                  placeholder="123456"
                  className="w-full bg-canvas border border-line rounded-xl py-2.5 pl-10 pr-4 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-brand transition-colors tracking-widest"
                  required
                />
              </div>
              <button
                type="button"
                onClick={() => {
                  setOtpSent(false);
                  setOtp('');
                  setError(null);
                }}
                className="mt-2 text-xs text-brand hover:text-blue-300"
              >
                Change mobile number
              </button>
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-brand hover:bg-brand-hover text-white font-medium py-3 rounded-xl transition-colors shadow-lg shadow-blue-600/20 flex items-center justify-center gap-2 text-sm disabled:opacity-50"
          >
            {loading ? (
              <span>{otpSent ? 'Verifying OTP...' : 'Sending OTP...'}</span>
            ) : (
              <>
                <Shield className="w-4 h-4" /> {otpSent ? 'Verify & Sign In' : 'Send SMS OTP'}
              </>
            )}
          </button>
        </form>
        )}

        <div className="mt-6 text-center text-xs text-ink-muted">
          Don't have an account?{' '}
          <Link to="/signup" className="text-brand hover:text-blue-300 font-semibold transition-colors">
            Sign Up
          </Link>
        </div>

        <div className="mt-6 text-center text-xs text-ink-muted border-t border-line/80 pt-4">
          Access restricted strictly to authorized platform administrators.
        </div>
      </div>
    </div>
  );
};
