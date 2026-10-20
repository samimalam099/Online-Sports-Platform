import React, { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { authApi, RegisterPayload } from '../../api/auth.api';
import { Shield, Lock, Mail, User as UserIcon, Phone, Building2, Award, MapPin, AlertCircle, CheckCircle2, ArrowRight, Search } from 'lucide-react';
import appLogo from '../../assets/app_icon.png';

const INDIAN_CITIES = [
  { city: 'Mumbai', state: 'Maharashtra' },
  { city: 'Delhi', state: 'Delhi' },
  { city: 'Bengaluru', state: 'Karnataka' },
  { city: 'Hyderabad', state: 'Telangana' },
  { city: 'Chennai', state: 'Tamil Nadu' },
  { city: 'Kolkata', state: 'West Bengal' },
  { city: 'Ahmedabad', state: 'Gujarat' },
  { city: 'Pune', state: 'Maharashtra' },
  { city: 'Jaipur', state: 'Rajasthan' },
  { city: 'Lucknow', state: 'Uttar Pradesh' },
  { city: 'Chandigarh', state: 'Punjab/Haryana' },
  { city: 'Surat', state: 'Gujarat' },
  { city: 'Indore', state: 'Madhya Pradesh' },
  { city: 'Patna', state: 'Bihar' },
  { city: 'Bhopal', state: 'Madhya Pradesh' },
  { city: 'Nagpur', state: 'Maharashtra' },
  { city: 'Visakhapatnam', state: 'Andhra Pradesh' },
  { city: 'Vadodara', state: 'Gujarat' },
  { city: 'Coimbatore', state: 'Tamil Nadu' },
  { city: 'Kochi', state: 'Kerala' },
];

export const RegisterPage: React.FC = () => {
  const navigate = useNavigate();
  
  const [formData, setFormData] = useState<RegisterPayload>({
    name: '',
    email: '',
    mobile: '',
    password: '',
    role: 'PLAYER',
    organizationName: '',
    specialization: '',
    city: 'Mumbai',
    state: 'Maharashtra',
    country: 'India',
  });

  const [confirmPassword, setConfirmPassword] = useState('');
  const [citySearch, setCitySearch] = useState('');
  const [showCityModal, setShowCityModal] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
  const strongPasswordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_#^~+-=])[A-Za-z\d@$!%*?&_#^~+-=]{8,}$/;

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSuccess(null);

    if (!formData.name.trim()) {
      setError('Full Name is required.');
      return;
    }

    if (!formData.email || !formData.email.trim()) {
      setError('Email Address is required.');
      return;
    }

    if (!emailRegex.test(formData.email.trim())) {
      setError('Please enter a valid Gmail / Email address (e.g. name@gmail.com).');
      return;
    }

    if (!formData.mobile || !formData.mobile.trim()) {
      setError('Mobile Number is required.');
      return;
    }

    if (!/^[0-9]{10}$/.test(formData.mobile.trim())) {
      setError('Mobile number must be a valid 10-digit number.');
      return;
    }

    if (!formData.city || !formData.city.trim()) {
      setError('City selection is required.');
      return;
    }

    if (!formData.state || !formData.state.trim()) {
      setError('State selection is required.');
      return;
    }

    if (!formData.password) {
      setError('Password is required.');
      return;
    }

    if (!strongPasswordRegex.test(formData.password)) {
      setError('Strong Password Required: Must be at least 8 characters and include uppercase, lowercase, number, and special character (e.g. Pass@123).');
      return;
    }

    if (!confirmPassword) {
      setError('Confirm Password is required.');
      return;
    }

    if (formData.password !== confirmPassword) {
      setError('Passwords do not match. Please verify your password.');
      return;
    }

    if (formData.role === 'ORGANIZER' && !formData.organizationName?.trim()) {
      setError('Organization name is required for Event Organizers.');
      return;
    }

    if (formData.role === 'COACH' && !formData.specialization?.trim()) {
      setError('Specialization is required for Coaches.');
      return;
    }

    setLoading(true);

    try {
      const payload: RegisterPayload = {
        name: formData.name.trim(),
        email: formData.email.trim(),
        mobile: formData.mobile?.trim() || undefined,
        password: formData.password,
        role: formData.role,
        city: formData.city?.trim() || 'Mumbai',
        state: formData.state?.trim() || 'Maharashtra',
        country: formData.country || 'India',
        organizationName: formData.role === 'ORGANIZER' ? formData.organizationName?.trim() : undefined,
        specialization: formData.role === 'COACH' ? formData.specialization?.trim() : undefined,
      };

      await authApi.register(payload);
      setSuccess('Account created successfully! Redirecting to login...');
      setTimeout(() => {
        navigate('/login');
      }, 2000);
    } catch (err: any) {
      let msg = err.response?.data?.message || err.message || 'Registration failed. Please try again.';
      if (Array.isArray(msg)) msg = msg.join(', ');
      setError(typeof msg === 'string' ? msg : JSON.stringify(msg));
    } finally {
      setLoading(false);
    }
  };

  const filteredCities = INDIAN_CITIES.filter(
    (item) =>
      item.city.toLowerCase().includes(citySearch.toLowerCase()) ||
      item.state.toLowerCase().includes(citySearch.toLowerCase())
  );

  return (
    <div className="min-h-screen bg-slate-950 flex items-center justify-center p-4 relative overflow-hidden py-12">
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-blue-600/10 blur-3xl rounded-full pointer-events-none" />

      <div className="w-full max-w-lg bg-slate-900 border border-slate-800 rounded-2xl shadow-2xl p-8 relative z-10">
        <div className="text-center mb-8">
          <div className="inline-flex p-2.5 bg-white rounded-2xl mb-3 shadow-lg shadow-blue-500/10 border border-slate-700/30">
            <img src={appLogo} alt="Playxera Logo" className="w-10 h-10 object-contain" />
          </div>
          <h1 className="text-2xl font-bold text-slate-100 tracking-tight">PLAYXERA</h1>
          <p className="text-xs text-slate-400 mt-1 flex items-center justify-center gap-1 font-medium">
            <Shield className="w-3.5 h-3.5 text-blue-400" /> Create Platform Account
          </p>
        </div>

        {success && (
          <div className="mb-6 p-3.5 bg-emerald-500/10 border border-emerald-500/20 rounded-xl flex items-center gap-2.5 text-xs text-emerald-400">
            <CheckCircle2 className="w-4 h-4 shrink-0" />
            <span>{success}</span>
          </div>
        )}

        {error && (
          <div className="mb-6 p-3.5 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-start gap-2.5 text-xs text-rose-400">
            <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
            <span>{error}</span>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-2">
              Select Role
            </label>
            <div className="grid grid-cols-3 gap-2">
              {[
                { id: 'PLAYER', label: 'Player', icon: UserIcon },
                { id: 'ORGANIZER', label: 'Organizer', icon: Building2 },
                { id: 'COACH', label: 'Coach', icon: Award },
              ].map((r) => {
                const Icon = r.icon;
                const active = formData.role === r.id;
                return (
                  <button
                    key={r.id}
                    type="button"
                    onClick={() => setFormData({ ...formData, role: r.id as any })}
                    className={`flex flex-col items-center justify-center p-3 rounded-xl border text-xs font-medium transition-all ${
                      active
                        ? 'bg-blue-600/20 border-blue-500 text-blue-400 shadow-md shadow-blue-500/10'
                        : 'bg-slate-950 border-slate-800 text-slate-400 hover:border-slate-700 hover:text-slate-300'
                    }`}
                  >
                    <Icon className="w-5 h-5 mb-1" />
                    {r.label}
                  </button>
                );
              })}
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
              Full Name *
            </label>
            <div className="relative">
              <UserIcon className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                name="name"
                value={formData.name}
                onChange={handleChange}
                placeholder="e.g. Alex Morgan"
                className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                required
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Email Address (Gmail) *
              </label>
              <div className="relative">
                <Mail className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="email"
                  name="email"
                  value={formData.email}
                  onChange={handleChange}
                  placeholder="alex@gmail.com"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Mobile Number *
              </label>
              <div className="relative">
                <Phone className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="tel"
                  name="mobile"
                  value={formData.mobile}
                  onChange={handleChange}
                  placeholder="9876543210"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>
          </div>

          {formData.role === 'ORGANIZER' && (
            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Organization Name *
              </label>
              <div className="relative">
                <Building2 className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  name="organizationName"
                  value={formData.organizationName}
                  onChange={handleChange}
                  placeholder="e.g. Apex Sports League"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>
          )}

          {formData.role === 'COACH' && (
            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Specialization *
              </label>
              <div className="relative">
                <Award className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  name="specialization"
                  value={formData.specialization}
                  onChange={handleChange}
                  placeholder="e.g. Cricket Fast Bowling & Batting"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>
          )}

          {/* Searchable City & State Inputs */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                City (Click to Search) *
              </label>
              <div className="relative cursor-pointer" onClick={() => setShowCityModal(true)}>
                <MapPin className="w-4 h-4 text-blue-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  name="city"
                  value={formData.city}
                  readOnly
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 cursor-pointer focus:outline-none focus:border-blue-500 transition-colors"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                State *
              </label>
              <input
                type="text"
                name="state"
                value={formData.state}
                readOnly
                className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 px-4 text-sm text-slate-400 cursor-not-allowed"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Password *
              </label>
              <div className="relative">
                <Lock className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="password"
                  name="password"
                  value={formData.password}
                  onChange={handleChange}
                  placeholder="••••••••••••"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
              <div className="mt-1.5 flex flex-wrap gap-1.5">
                <span className={`text-[10px] px-2 py-0.5 rounded-md border font-medium ${formData.password.length >= 8 ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-400' : 'bg-slate-950 border-slate-800 text-slate-500'}`}>8+ Chars</span>
                <span className={`text-[10px] px-2 py-0.5 rounded-md border font-medium ${/[A-Z]/.test(formData.password) ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-400' : 'bg-slate-950 border-slate-800 text-slate-500'}`}>A-Z Uppercase</span>
                <span className={`text-[10px] px-2 py-0.5 rounded-md border font-medium ${/[a-z]/.test(formData.password) ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-400' : 'bg-slate-950 border-slate-800 text-slate-500'}`}>a-z Lowercase</span>
                <span className={`text-[10px] px-2 py-0.5 rounded-md border font-medium ${/[0-9]/.test(formData.password) ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-400' : 'bg-slate-950 border-slate-800 text-slate-500'}`}>0-9 Number</span>
                <span className={`text-[10px] px-2 py-0.5 rounded-md border font-medium ${/[@$!%*?&_#^~+-=]/.test(formData.password) ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-400' : 'bg-slate-950 border-slate-800 text-slate-500'}`}>@#$% Symbol</span>
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold text-slate-300 uppercase tracking-wider mb-1.5">
                Confirm Password *
              </label>
              <div className="relative">
                <Lock className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="password"
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  placeholder="••••••••••••"
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2.5 pl-10 pr-4 text-sm text-slate-100 placeholder-slate-600 focus:outline-none focus:border-blue-500 transition-colors"
                  required
                />
              </div>
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-blue-600 hover:bg-blue-500 text-white font-medium py-3 rounded-xl transition-colors shadow-lg shadow-blue-600/20 flex items-center justify-center gap-2 text-sm disabled:opacity-50 mt-4"
          >
            {loading ? (
              <span>Creating Account...</span>
            ) : (
              <>
                Create Playxera Account <ArrowRight className="w-4 h-4" />
              </>
            )}
          </button>
        </form>

        <div className="mt-6 text-center text-xs text-slate-400 pt-4 border-t border-slate-800">
          Already have an account?{' '}
          <Link to="/login" className="text-blue-400 hover:text-blue-300 font-semibold transition-colors">
            Sign In
          </Link>
        </div>
      </div>

      {/* City Search Modal */}
      {showCityModal && (
        <div className="fixed inset-0 bg-slate-950/80 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="bg-slate-900 border border-slate-800 rounded-2xl w-full max-w-md p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold text-slate-100">Select City & State</h3>
              <button onClick={() => setShowCityModal(false)} className="text-slate-400 hover:text-slate-200 text-sm">
                ✕
              </button>
            </div>
            <div className="relative">
              <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                placeholder="Search city or state..."
                value={citySearch}
                onChange={(e) => setCitySearch(e.target.value)}
                className="w-full bg-slate-950 border border-slate-800 rounded-xl py-2 pl-10 pr-4 text-sm text-slate-100 focus:outline-none focus:border-blue-500"
              />
            </div>
            <div className="max-h-60 overflow-y-auto space-y-1 pr-1">
              {filteredCities.map((item) => (
                <button
                  key={item.city}
                  type="button"
                  onClick={() => {
                    setFormData({ ...formData, city: item.city, state: item.state });
                    setShowCityModal(false);
                  }}
                  className="w-full text-left p-2.5 rounded-xl hover:bg-slate-800 flex items-center justify-between text-sm transition-colors"
                >
                  <span className="text-slate-100 font-medium">{item.city}</span>
                  <span className="text-xs text-slate-400">{item.state}</span>
                </button>
              ))}
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
