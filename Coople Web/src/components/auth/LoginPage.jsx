import React, { useState } from 'react';
import { Lock, Mail, Eye, EyeOff, ShieldCheck, ArrowRight, Sparkles, Building2, Store, Users, CheckCircle2 } from 'lucide-react';
import { useAuth, DEMO_ACCOUNTS } from '../../context/AuthContext';

export default function LoginPage() {
  const { login, demoLogin, authError, setAuthError } = useAuth();
  
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!email || !password) {
      setAuthError('Please enter both username/email and password.');
      return;
    }
    setIsLoading(true);
    setTimeout(() => {
      login(email, password);
      setIsLoading(false);
    }, 400);
  };

  const handleQuickLogin = (roleKey) => {
    setIsLoading(true);
    const acc = DEMO_ACCOUNTS[roleKey];
    setEmail(acc.email);
    setPassword(acc.password);
    setTimeout(() => {
      demoLogin(roleKey);
      setIsLoading(false);
    }, 300);
  };

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      flexDirection: 'column',
      justifyContent: 'center',
      alignItems: 'center',
      background: 'radial-gradient(circle at 50% 20%, #1e0a33 0%, #0c0517 60%, #06020a 100%)',
      padding: '24px',
      position: 'relative',
      overflow: 'hidden'
    }}>
      {/* Background ambient lighting */}
      <div style={{
        position: 'absolute',
        top: '10%',
        left: '50%',
        transform: 'translateX(-50%)',
        width: '600px',
        height: '400px',
        borderRadius: '50%',
        background: 'radial-gradient(circle, rgba(255, 90, 121, 0.15) 0%, rgba(168, 85, 247, 0.12) 40%, transparent 70%)',
        filter: 'blur(50px)',
        pointerEvents: 'none'
      }} />

      {/* Login Container Card */}
      <div className="glass-panel-glow" style={{
        width: '100%',
        maxWidth: '460px',
        padding: '36px 32px',
        display: 'flex',
        flexDirection: 'column',
        gap: '24px',
        position: 'relative',
        zIndex: 10,
        boxShadow: '0 20px 60px rgba(0, 0, 0, 0.7), 0 0 30px rgba(168, 85, 247, 0.2)'
      }}>
        
        {/* Brand Header */}
        <div style={{ textAlign: 'center' }}>
          <img 
            src="/coople_logo.png" 
            alt="Coople" 
            style={{ 
              height: '48px', 
              objectFit: 'contain',
              filter: 'drop-shadow(0 4px 14px rgba(255, 90, 121, 0.4))',
              marginBottom: '14px'
            }} 
          />
          <h1 style={{ fontSize: '1.45rem', fontWeight: 800, letterSpacing: '-0.02em', color: 'var(--text-primary)' }}>
            Partner & Admin Web Portal
          </h1>
          <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginTop: '6px', lineHeight: '1.4' }}>
            Operational suite for partner venues & platform managers.
          </p>
        </div>

        {/* Error Notification */}
        {authError && (
          <div style={{
            background: 'rgba(244, 63, 94, 0.15)',
            border: '1px solid rgba(244, 63, 94, 0.4)',
            borderRadius: 'var(--radius-sm)',
            padding: '10px 14px',
            fontSize: '0.8rem',
            color: '#FDA4AF',
            display: 'flex',
            alignItems: 'center',
            gap: '8px'
          }}>
            <span>⚠️</span>
            <span>{authError}</span>
          </div>
        )}

        {/* Standard Login Form */}
        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div>
            <label style={{ display: 'block', fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-secondary)', marginBottom: '6px' }}>
              Username or Email
            </label>
            <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
              <Mail size={16} style={{ position: 'absolute', left: '14px', color: 'var(--text-dim)' }} />
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="manager@roastery.com"
                style={{
                  width: '100%',
                  background: 'rgba(255, 255, 255, 0.05)',
                  border: '1px solid rgba(255, 255, 255, 0.12)',
                  borderRadius: 'var(--radius-md)',
                  padding: '12px 14px 12px 40px',
                  color: '#FFFFFF',
                  fontSize: '0.9rem',
                  fontFamily: 'var(--font-sans)',
                  outline: 'none',
                  transition: 'border-color 0.2s'
                }}
              />
            </div>
          </div>

          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
              <label style={{ fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-secondary)' }}>
                Password
              </label>
              <span style={{ fontSize: '0.75rem', color: 'var(--brand-pink)', cursor: 'pointer' }}>
                Forgot?
              </span>
            </div>
            <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
              <Lock size={16} style={{ position: 'absolute', left: '14px', color: 'var(--text-dim)' }} />
              <input
                type={showPassword ? 'text' : 'password'}
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="••••••••••••"
                style={{
                  width: '100%',
                  background: 'rgba(255, 255, 255, 0.05)',
                  border: '1px solid rgba(255, 255, 255, 0.12)',
                  borderRadius: 'var(--radius-md)',
                  padding: '12px 42px 12px 40px',
                  color: '#FFFFFF',
                  fontSize: '0.9rem',
                  fontFamily: 'var(--font-sans)',
                  outline: 'none',
                  transition: 'border-color 0.2s'
                }}
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                style={{
                  position: 'absolute',
                  right: '12px',
                  background: 'transparent',
                  border: 'none',
                  color: 'var(--text-dim)',
                  cursor: 'pointer',
                  display: 'flex',
                  alignItems: 'center'
                }}
              >
                {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
              </button>
            </div>
          </div>

          <button
            type="submit"
            disabled={isLoading}
            className="btn-primary"
            style={{ width: '100%', padding: '13px', fontSize: '0.95rem', marginTop: '4px' }}
          >
            {isLoading ? 'Signing In...' : 'Sign In to Dashboard'}
            <ArrowRight size={16} />
          </button>
        </form>

        {/* Separator */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', color: 'var(--text-dim)', fontSize: '0.75rem' }}>
          <div style={{ flex: 1, height: '1px', background: 'rgba(255, 255, 255, 0.08)' }} />
          <span>OR 1-CLICK DEMO LOGIN</span>
          <div style={{ flex: 1, height: '1px', background: 'rgba(255, 255, 255, 0.08)' }} />
        </div>

        {/* Quick Demo Login Cards */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
          
          <button
            type="button"
            onClick={() => handleQuickLogin('manager')}
            style={{
              padding: '10px 14px',
              borderRadius: 'var(--radius-md)',
              background: 'rgba(255, 90, 121, 0.08)',
              border: '1px solid rgba(255, 90, 121, 0.3)',
              color: '#FFFFFF',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              transition: 'all 0.2s',
              textAlign: 'left'
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <div style={{ width: '30px', height: '30px', borderRadius: '50%', background: 'rgba(255, 90, 121, 0.2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--brand-pink)' }}>
                <Store size={15} />
              </div>
              <div>
                <div style={{ fontSize: '0.85rem', fontWeight: 700 }}>Venue Manager (Partner)</div>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>The Roastery • Geofence, Perks & Billing</div>
              </div>
            </div>
            <span className="badge badge-rose" style={{ fontSize: '0.65rem' }}>Active Cafe</span>
          </button>

          <button
            type="button"
            onClick={() => handleQuickLogin('admin')}
            style={{
              padding: '10px 14px',
              borderRadius: 'var(--radius-md)',
              background: 'rgba(168, 85, 247, 0.08)',
              border: '1px solid rgba(168, 85, 247, 0.3)',
              color: '#FFFFFF',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              transition: 'all 0.2s',
              textAlign: 'left'
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <div style={{ width: '30px', height: '30px', borderRadius: '50%', background: 'rgba(168, 85, 247, 0.2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#C084FC' }}>
                <Building2 size={15} />
              </div>
              <div>
                <div style={{ fontSize: '0.85rem', fontWeight: 700 }}>Platform Super Admin</div>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Coople HQ • Multi-Venue & Merchant Approvals</div>
              </div>
            </div>
            <span className="badge badge-purple" style={{ fontSize: '0.65rem' }}>Global HQ</span>
          </button>

          <button
            type="button"
            onClick={() => handleQuickLogin('staff')}
            style={{
              padding: '10px 14px',
              borderRadius: 'var(--radius-md)',
              background: 'rgba(6, 182, 212, 0.08)',
              border: '1px solid rgba(6, 182, 212, 0.3)',
              color: '#FFFFFF',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              transition: 'all 0.2s',
              textAlign: 'left'
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <div style={{ width: '30px', height: '30px', borderRadius: '50%', background: 'rgba(6, 182, 212, 0.2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#06B6D4' }}>
                <Users size={15} />
              </div>
              <div>
                <div style={{ fontSize: '0.85rem', fontWeight: 700 }}>Floor Staff Member</div>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Table-side PIN & Optical QR Verification</div>
              </div>
            </div>
            <span className="badge badge-cyan" style={{ fontSize: '0.65rem' }}>Floor Assist</span>
          </button>

        </div>

        {/* Security Trust Footnote */}
        <div style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          gap: '8px',
          fontSize: '0.75rem',
          color: 'var(--text-dim)',
          textAlign: 'center',
          borderTop: '1px solid rgba(255, 255, 255, 0.06)',
          paddingTop: '16px'
        }}>
          <ShieldCheck size={14} style={{ color: 'var(--status-emerald)' }} />
          <span>Zero GPS History Stored • 256-Bit Encrypted JWT Auth</span>
        </div>

      </div>
    </div>
  );
}
