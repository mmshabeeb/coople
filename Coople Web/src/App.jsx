import React, { useState, useEffect } from 'react';
import Header from './components/common/Header';
import PartnerDashboard from './components/partner/PartnerDashboard';
import MobileSimulator from './components/mobile/MobileSimulator';
import TechSpecsHub from './components/specs/TechSpecsHub';
import SuperAdminDashboard from './components/admin/SuperAdminDashboard';
import LoginPage from './components/auth/LoginPage';
import { AuthProvider, useAuth } from './context/AuthContext';

function AppContent() {
  const { user } = useAuth();
  
  // Set initial tab based on role
  const [activeTab, setActiveTab] = useState(user?.role === 'SUPER_ADMIN' ? 'admin' : 'partner');
  const [resetKey, setResetKey] = useState(0);

  // Sync activeTab when user logs in or switches account
  useEffect(() => {
    if (user?.role === 'SUPER_ADMIN') {
      setActiveTab('admin');
    } else if (user) {
      setActiveTab('partner');
    }
  }, [user?.role]);

  const handleResetSimulation = () => {
    setResetKey(prev => prev + 1);
  };

  const handleInspectVenue = (venueId) => {
    // Jump from Super Admin to Partner Dashboard for that venue
    setActiveTab('partner');
  };

  // If unauthenticated, display the Login Gateway
  if (!user) {
    return <LoginPage />;
  }

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', background: 'var(--bg-primary)' }}>
      {/* Persistent Navigation Header */}
      <Header 
        activeTab={activeTab} 
        setActiveTab={setActiveTab} 
        onResetSimulation={handleResetSimulation} 
      />

      {/* Main Perspective Body */}
      <main key={resetKey} style={{ flex: 1, paddingBottom: '60px' }}>
        {activeTab === 'admin' && (
          <SuperAdminDashboard onInspectVenue={handleInspectVenue} />
        )}
        {activeTab === 'partner' && (
          <PartnerDashboard />
        )}
        {activeTab === 'mobile' && (
          <MobileSimulator />
        )}
        {activeTab === 'specs' && (
          <TechSpecsHub />
        )}
      </main>

      {/* Persistent Footer */}
      <footer style={{
        borderTop: '1px solid rgba(255, 255, 255, 0.08)',
        background: 'rgba(7, 3, 12, 0.8)',
        backdropFilter: 'blur(12px)',
        padding: '18px 28px',
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        flexWrap: 'wrap',
        gap: '12px',
        fontSize: '0.8rem',
        color: 'var(--text-muted)'
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <span style={{ fontWeight: 700, color: 'var(--text-primary)' }}>Coople</span>
          <span>•</span>
          <span>Meet your couple.</span>
          <span>•</span>
          <span className="text-gradient" style={{ fontWeight: 600 }}>Meet First, Match Later</span>
        </div>

        <div style={{ display: 'flex', gap: '20px' }}>
          <span>Active Role: <strong style={{ color: 'var(--text-primary)' }}>{user.roleTitle}</strong></span>
          <span>Zero GPS History Stored</span>
          <span>Double-Blind Graceful Rejection</span>
        </div>
      </footer>
    </div>
  );
}

export default function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}
