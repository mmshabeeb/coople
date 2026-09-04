import React from 'react';
import { 
  Store, Smartphone, Cpu, Building2, Radio, 
  LogOut, User, CheckCircle2, RotateCcw 
} from 'lucide-react';
import { useAuth } from '../../context/AuthContext';

export default function Header({ activeTab, setActiveTab, onResetSimulation }) {
  const { user, logout } = useAuth();
  const isSuperAdmin = user?.role === 'SUPER_ADMIN';

  return (
    <header style={{
      position: 'sticky',
      top: 0,
      zIndex: 1000,
      background: 'rgba(12, 6, 23, 0.9)',
      backdropFilter: 'blur(20px)',
      WebkitBackdropFilter: 'blur(20px)',
      borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
      padding: '12px 28px',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      flexWrap: 'wrap',
      gap: '16px'
    }}>
      {/* Left: Branding */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
        <div 
          style={{ display: 'flex', alignItems: 'center', gap: '12px', cursor: 'pointer' }}
          onClick={() => setActiveTab(isSuperAdmin ? 'admin' : 'partner')}
        >
          <img 
            src="/coople_logo.png" 
            alt="Coople Logo" 
            style={{ 
              height: '38px', 
              objectFit: 'contain',
              filter: 'drop-shadow(0 2px 10px rgba(255, 90, 121, 0.35))'
            }} 
          />
        </div>
        <div style={{ height: '24px', width: '1px', background: 'rgba(255, 255, 255, 0.15)' }} />
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <span className="badge badge-purple" style={{ textTransform: 'none', fontSize: '0.8rem', padding: '3px 10px' }}>
            <Radio size={12} className="animate-pulse" style={{ color: '#FF5A79' }} />
            Meet First, Match Later
          </span>
        </div>
      </div>

      {/* Center: Navigation Switcher */}
      <nav style={{
        display: 'flex',
        alignItems: 'center',
        background: 'rgba(255, 255, 255, 0.05)',
        border: '1px solid rgba(255, 255, 255, 0.1)',
        borderRadius: 'var(--radius-pill)',
        padding: '4px',
        gap: '4px'
      }}>
        {isSuperAdmin && (
          <button
            onClick={() => setActiveTab('admin')}
            style={{
              padding: '8px 18px',
              borderRadius: 'var(--radius-pill)',
              border: 'none',
              fontFamily: 'var(--font-sans)',
              fontSize: '0.85rem',
              fontWeight: 600,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              transition: 'all 0.2s ease',
              background: activeTab === 'admin' ? 'var(--brand-gradient)' : 'transparent',
              color: activeTab === 'admin' ? '#FFFFFF' : 'var(--text-secondary)',
              boxShadow: activeTab === 'admin' ? '0 4px 14px rgba(255, 90, 121, 0.35)' : 'none'
            }}
          >
            <Building2 size={16} />
            Super Admin HQ
          </button>
        )}

        <button
          onClick={() => setActiveTab('partner')}
          style={{
            padding: '8px 18px',
            borderRadius: 'var(--radius-pill)',
            border: 'none',
            fontFamily: 'var(--font-sans)',
            fontSize: '0.85rem',
            fontWeight: 600,
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            transition: 'all 0.2s ease',
            background: activeTab === 'partner' ? 'var(--brand-gradient)' : 'transparent',
            color: activeTab === 'partner' ? '#FFFFFF' : 'var(--text-secondary)',
            boxShadow: activeTab === 'partner' ? '0 4px 14px rgba(255, 90, 121, 0.35)' : 'none'
          }}
        >
          <Store size={16} />
          Partner Venue Portal
        </button>

        <button
          onClick={() => setActiveTab('mobile')}
          style={{
            padding: '8px 18px',
            borderRadius: 'var(--radius-pill)',
            border: 'none',
            fontFamily: 'var(--font-sans)',
            fontSize: '0.85rem',
            fontWeight: 600,
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            transition: 'all 0.2s ease',
            background: activeTab === 'mobile' ? 'var(--brand-gradient)' : 'transparent',
            color: activeTab === 'mobile' ? '#FFFFFF' : 'var(--text-secondary)',
            boxShadow: activeTab === 'mobile' ? '0 4px 14px rgba(255, 90, 121, 0.35)' : 'none'
          }}
        >
          <Smartphone size={16} />
          Mobile Simulator (Dual Sync)
        </button>

        <button
          onClick={() => setActiveTab('specs')}
          style={{
            padding: '8px 18px',
            borderRadius: 'var(--radius-pill)',
            border: 'none',
            fontFamily: 'var(--font-sans)',
            fontSize: '0.85rem',
            fontWeight: 600,
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            transition: 'all 0.2s ease',
            background: activeTab === 'specs' ? 'var(--brand-gradient)' : 'transparent',
            color: activeTab === 'specs' ? '#FFFFFF' : 'var(--text-secondary)',
            boxShadow: activeTab === 'specs' ? '0 4px 14px rgba(255, 90, 121, 0.35)' : 'none'
          }}
        >
          <Cpu size={16} />
          Hybrid BLE Specs
        </button>
      </nav>

      {/* Right: User Profile Badge & Logout */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
        {user ? (
          <div style={{
            display: 'flex',
            alignItems: 'center',
            gap: '10px',
            background: 'rgba(255, 255, 255, 0.05)',
            border: '1px solid rgba(255, 255, 255, 0.1)',
            padding: '4px 12px 4px 8px',
            borderRadius: 'var(--radius-pill)'
          }}>
            <div style={{
              width: '28px',
              height: '28px',
              borderRadius: '50%',
              background: isSuperAdmin ? 'var(--brand-purple)' : 'var(--brand-pink)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: '#FFFFFF',
              fontWeight: 700,
              fontSize: '0.75rem'
            }}>
              {user.name.charAt(0)}
            </div>

            <div style={{ display: 'flex', flexDirection: 'column' }}>
              <span style={{ fontSize: '0.8rem', fontWeight: 700, color: 'var(--text-primary)' }}>
                {user.name}
              </span>
              <span style={{ fontSize: '0.65rem', color: isSuperAdmin ? '#C084FC' : 'var(--brand-pink)' }}>
                {user.roleTitle}
              </span>
            </div>

            <button
              onClick={logout}
              className="btn-ghost"
              title="Sign Out"
              style={{ padding: '4px', marginLeft: '4px', color: '#FDA4AF' }}
            >
              <LogOut size={14} />
            </button>
          </div>
        ) : (
          <div style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            background: 'rgba(16, 185, 129, 0.1)',
            border: '1px solid rgba(16, 185, 129, 0.25)',
            padding: '6px 14px',
            borderRadius: 'var(--radius-pill)',
            fontSize: '0.8rem',
            color: 'var(--status-emerald)'
          }}>
            <span style={{ width: '8px', height: '8px', borderRadius: '50%', background: 'var(--status-emerald)' }} />
            <span>Sub-3m BLE Engine: Active</span>
          </div>
        )}
      </div>
    </header>
  );
}
