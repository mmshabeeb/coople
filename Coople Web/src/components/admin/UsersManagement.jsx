import React, { useState } from 'react';
import { 
  Users, Search, Filter, ShieldCheck, ShieldAlert, CheckCircle2, 
  XCircle, Smartphone, Store, Eye, MoreVertical, X, Phone, Mail, 
  Calendar, Award, Sparkles, AlertTriangle, RefreshCw, Lock
} from 'lucide-react';

export default function UsersManagement() {
  const [filterType, setFilterType] = useState('all'); // 'all', 'app_users', 'venue_staff'
  const [filterStatus, setFilterStatus] = useState('all'); // 'all', 'active', 'suspended', 'flagged'
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedUser, setSelectedUser] = useState(null);

  // Comprehensive mock users dataset
  const [users, setUsers] = useState([
    {
      id: 'usr_app_8192',
      name: 'Maya Sen',
      type: 'APP_MEMBER',
      role: 'Mobile Member',
      profession: 'Lead UX Designer',
      email: 'maya.sen@design.co',
      phone: '+91 98451 22334',
      city: 'Kozhikode',
      venueAffiliation: null,
      avatarBg: '#FF5A79',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 98,
      completedMeetups: 14,
      matchRate: 72,
      vibeTags: ['Espresso & Work', 'Art & Culture'],
      status: 'ACTIVE',
      joinedDate: 'Jun 12, 2026',
      coopleTier: 'Coople Plus'
    },
    {
      id: 'usr_app_3049',
      name: 'Leo Varma',
      type: 'APP_MEMBER',
      role: 'Mobile Member',
      profession: 'Urban Architect',
      email: 'leo.varma@arch.studio',
      phone: '+91 98110 55667',
      city: 'Kozhikode',
      venueAffiliation: null,
      avatarBg: '#06B6D4',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 95,
      completedMeetups: 11,
      matchRate: 68,
      vibeTags: ['Espresso & Work', 'Casual Conversation'],
      status: 'ACTIVE',
      joinedDate: 'Jun 28, 2026',
      coopleTier: 'Standard'
    },
    {
      id: 'usr_app_4821',
      name: 'Aisha Khan',
      type: 'APP_MEMBER',
      role: 'Mobile Member',
      profession: 'Cultural Journalist',
      email: 'aisha.k@press.in',
      phone: '+91 97230 44119',
      city: 'Bangalore',
      venueAffiliation: null,
      avatarBg: '#A855F7',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 99,
      completedMeetups: 18,
      matchRate: 80,
      vibeTags: ['Art & Culture', 'Book Exchange'],
      status: 'ACTIVE',
      joinedDate: 'May 04, 2026',
      coopleTier: 'Coople Plus'
    },
    {
      id: 'usr_app_1928',
      name: 'Rohan Kapoor',
      type: 'APP_MEMBER',
      role: 'Mobile Member',
      profession: 'Systems Engineer',
      email: 'rohan.k@tech.io',
      phone: '+91 99882 33441',
      city: 'Mumbai',
      venueAffiliation: null,
      avatarBg: '#F59E0B',
      otpVerified: true,
      biometricVerified: false,
      trustScore: 78,
      completedMeetups: 3,
      matchRate: 50,
      vibeTags: ['Espresso & Work'],
      status: 'FLAGGED',
      joinedDate: 'Aug 19, 2026',
      coopleTier: 'Standard'
    },
    {
      id: 'usr_app_9912',
      name: 'Kabir Mehta',
      type: 'APP_MEMBER',
      role: 'Mobile Member',
      profession: 'Fintech Trader',
      email: 'kabir.m@alpha.cap',
      phone: '+91 98765 43210',
      city: 'Mumbai',
      venueAffiliation: null,
      avatarBg: '#64748B',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 58,
      completedMeetups: 7,
      matchRate: 33,
      vibeTags: ['Casual Conversation'],
      status: 'SUSPENDED',
      joinedDate: 'Apr 11, 2026',
      coopleTier: 'Standard'
    },
    {
      id: 'usr_ven_014_mgr',
      name: 'Arun Nair',
      type: 'VENUE_STAFF',
      role: 'VENUE_MANAGER',
      profession: 'General Manager',
      email: 'manager@roastery.com',
      phone: '+91 94471 00223',
      city: 'Kozhikode',
      venueAffiliation: 'The Roastery & Artisan Lab',
      avatarBg: '#FF5A79',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 100,
      completedMeetups: 142, // venue level
      matchRate: 94,
      vibeTags: ['Venue Host'],
      status: 'ACTIVE',
      joinedDate: 'Jan 15, 2026',
      coopleTier: 'Partner Admin'
    },
    {
      id: 'usr_ven_014_stf',
      name: 'Kavya Pillai',
      type: 'VENUE_STAFF',
      role: 'FLOOR_STAFF',
      profession: 'Floor Supervisor',
      email: 'staff@roastery.com',
      phone: '+91 94472 11334',
      city: 'Kozhikode',
      venueAffiliation: 'The Roastery & Artisan Lab',
      avatarBg: '#06B6D4',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 100,
      completedMeetups: 89,
      matchRate: 92,
      vibeTags: ['Floor Staff'],
      status: 'ACTIVE',
      joinedDate: 'Feb 01, 2026',
      coopleTier: 'Partner Staff'
    },
    {
      id: 'usr_ven_002_mgr',
      name: 'Nikhil Verma',
      type: 'VENUE_STAFF',
      role: 'OWNER',
      profession: 'Co-Founder & Head Roaster',
      email: 'nikhil@thirdwave.in',
      phone: '+91 98450 11223',
      city: 'Bangalore',
      venueAffiliation: 'Third Wave Artisan Lounge',
      avatarBg: '#A855F7',
      otpVerified: true,
      biometricVerified: true,
      trustScore: 100,
      completedMeetups: 210,
      matchRate: 96,
      vibeTags: ['Venue Host'],
      status: 'ACTIVE',
      joinedDate: 'Mar 10, 2026',
      coopleTier: 'Partner Admin'
    }
  ]);

  const [dbStatus, setDbStatus] = useState('checking'); // 'live', 'offline'

  // Fetch real users from backend SQLite database
  React.useEffect(() => {
    fetch('http://127.0.0.1:5000/api/v1/users')
      .then(res => res.json())
      .then(data => {
        if (data.success && data.data) {
          setDbStatus('live');
          const dbUsers = data.data.map(u => ({
            id: u.id,
            name: u.name,
            type: 'APP_MEMBER',
            role: 'Mobile Member',
            profession: u.occupation || 'Member',
            email: u.email,
            phone: u.phone,
            city: 'Kozhikode',
            venueAffiliation: null,
            avatarBg: '#FF5A79',
            otpVerified: true,
            biometricVerified: u.verificationStatus === 'verified',
            trustScore: 99,
            completedMeetups: 8,
            matchRate: 85,
            vibeTags: [u.zodiac || 'Authentic', u.interestedIn ? `Interested in ${u.interestedIn}` : 'Dating'],
            status: 'ACTIVE',
            joinedDate: new Date(u.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
            coopleTier: 'Coople Plus (SQLite DB)'
          }));

          setUsers(prev => {
            const dbIds = new Set(dbUsers.map(d => d.id));
            return [...dbUsers, ...prev.filter(p => !dbIds.has(p.id))];
          });
        }
      })
      .catch(() => setDbStatus('offline'));
  }, []);

  // Filter logic
  const filteredUsers = users.filter(u => {
    // Type filter
    if (filterType === 'app_users' && u.type !== 'APP_MEMBER') return false;
    if (filterType === 'venue_staff' && u.type !== 'VENUE_STAFF') return false;

    // Status filter
    if (filterStatus === 'active' && u.status !== 'ACTIVE') return false;
    if (filterStatus === 'suspended' && u.status !== 'SUSPENDED') return false;
    if (filterStatus === 'flagged' && u.status !== 'FLAGGED') return false;

    // Search query
    if (searchTerm) {
      const q = searchTerm.toLowerCase();
      const matchName = u.name.toLowerCase().includes(q);
      const matchEmail = u.email.toLowerCase().includes(q);
      const matchPhone = u.phone.includes(q);
      const matchId = u.id.toLowerCase().includes(q);
      const matchVenue = u.venueAffiliation?.toLowerCase().includes(q);
      if (!matchName && !matchEmail && !matchPhone && !matchId && !matchVenue) return false;
    }

    return true;
  });

  const toggleUserStatus = (id) => {
    setUsers(prev => prev.map(u => {
      if (u.id === id) {
        const nextStatus = u.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE';
        return { ...u, status: nextStatus };
      }
      return u;
    }));

    if (selectedUser && selectedUser.id === id) {
      setSelectedUser(prev => ({
        ...prev,
        status: prev.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE'
      }));
    }
  };

  const verifyUserBiometrics = (id) => {
    setUsers(prev => prev.map(u => {
      if (u.id === id) {
        return { ...u, biometricVerified: true, status: 'ACTIVE', trustScore: 92 };
      }
      return u;
    }));

    if (selectedUser && selectedUser.id === id) {
      setSelectedUser(prev => ({
        ...prev,
        biometricVerified: true,
        status: 'ACTIVE',
        trustScore: 92
      }));
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', position: 'relative' }}>
      
      {/* Header & Controls */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
            <Users style={{ color: 'var(--brand-purple)' }} size={24} />
            Users & Account Governance
          </h2>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
            Manage identity verification, trust scores, and account standing across mobile members and partner staff.
          </p>
        </div>

        {/* Global User Metric Badges */}
        <div style={{ display: 'flex', gap: '10px', alignItems: 'center' }}>
          {dbStatus === 'live' && (
            <div className="glass-panel" style={{ 
              padding: '8px 14px', 
              display: 'flex', 
              alignItems: 'center', 
              gap: '8px',
              border: '1px solid rgba(16, 185, 129, 0.3)',
              background: 'rgba(16, 185, 129, 0.08)'
            }}>
              <span style={{ 
                width: '8px', 
                height: '8px', 
                borderRadius: '50%', 
                backgroundColor: '#10B981',
                boxShadow: '0 0 8px #10B981'
              }} />
              <span style={{ fontSize: '0.75rem', fontWeight: 700, color: '#34D399' }}>
                SQLite DB Live (:5000)
              </span>
            </div>
          )}
          <div className="glass-panel" style={{ padding: '8px 16px', display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Total Accounts:</span>
            <span style={{ fontWeight: 800, color: 'var(--text-primary)' }}>{users.length}</span>
          </div>
          <div className="glass-panel" style={{ padding: '8px 16px', display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Verified Liveness:</span>
            <span style={{ fontWeight: 800, color: 'var(--status-emerald)' }}>
              {users.filter(u => u.biometricVerified).length} / {users.length}
            </span>
          </div>
        </div>
      </div>

      {/* Filter Ribbon & Search Bar */}
      <div className="glass-panel" style={{ padding: '16px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px' }}>
        
        {/* Left: Tab Selectors */}
        <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
          {[
            { id: 'all', label: 'All Accounts' },
            { id: 'app_users', label: 'Mobile App Members' },
            { id: 'venue_staff', label: 'Partner Venue Staff' }
          ].map(tab => (
            <button
              key={tab.id}
              onClick={() => setFilterType(tab.id)}
              className={filterType === tab.id ? 'btn-primary' : 'btn-secondary'}
              style={{ fontSize: '0.8rem', padding: '6px 14px' }}
            >
              {tab.label}
            </button>
          ))}
        </div>

        {/* Right: Search & Status Dropdown */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flex: 1, maxWidth: '480px', minWidth: '260px' }}>
          <div style={{ position: 'relative', flex: 1 }}>
            <Search size={15} style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-dim)' }} />
            <input
              type="text"
              placeholder="Search by name, email, phone, ID..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              style={{
                width: '100%',
                background: 'rgba(255, 255, 255, 0.05)',
                border: '1px solid rgba(255, 255, 255, 0.1)',
                borderRadius: 'var(--radius-pill)',
                padding: '8px 12px 8px 36px',
                color: '#fff',
                fontSize: '0.8rem',
                outline: 'none'
              }}
            />
          </div>

          <select
            value={filterStatus}
            onChange={(e) => setFilterStatus(e.target.value)}
            style={{
              background: 'rgba(255, 255, 255, 0.05)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              color: '#CBD5E1',
              borderRadius: 'var(--radius-pill)',
              padding: '8px 12px',
              fontSize: '0.8rem',
              outline: 'none'
            }}
          >
            <option value="all">Status: All</option>
            <option value="active">Active Only</option>
            <option value="flagged">Flagged</option>
            <option value="suspended">Suspended</option>
          </select>
        </div>

      </div>

      {/* Main Users Table */}
      <div className="glass-panel" style={{ padding: '20px', overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
          <thead>
            <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.1)', textAlign: 'left', color: 'var(--text-muted)' }}>
              <th style={{ padding: '12px 14px' }}>User Details</th>
              <th style={{ padding: '12px 14px' }}>Account Type & City</th>
              <th style={{ padding: '12px 14px' }}>Verification Status</th>
              <th style={{ padding: '12px 14px' }}>Trust Rating</th>
              <th style={{ padding: '12px 14px' }}>In-Person Meetups</th>
              <th style={{ padding: '12px 14px' }}>Status</th>
              <th style={{ padding: '12px 14px', textAlign: 'right' }}>Actions</th>
            </tr>
          </thead>
          <tbody>
            {filteredUsers.map(u => {
              const isStaff = u.type === 'VENUE_STAFF';

              return (
                <tr key={u.id} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.04)' }}>
                  
                  {/* User Details */}
                  <td style={{ padding: '14px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <div style={{
                        width: '36px',
                        height: '36px',
                        borderRadius: '50%',
                        background: u.avatarBg,
                        color: '#FFFFFF',
                        fontWeight: 700,
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        fontSize: '0.85rem'
                      }}>
                        {u.name.charAt(0)}
                      </div>
                      <div>
                        <div style={{ fontWeight: 700, color: 'var(--text-primary)', display: 'flex', alignItems: 'center', gap: '6px' }}>
                          {u.name}
                          {u.coopleTier === 'Coople Plus' && (
                            <span className="badge badge-purple" style={{ fontSize: '0.65rem', padding: '1px 6px' }}>VIP</span>
                          )}
                        </div>
                        <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                          {u.profession} • <span style={{ fontFamily: 'var(--font-mono)' }}>{u.id}</span>
                        </div>
                      </div>
                    </div>
                  </td>

                  {/* Account Type & City */}
                  <td style={{ padding: '14px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                      {isStaff ? <Store size={14} style={{ color: 'var(--brand-pink)' }} /> : <Smartphone size={14} style={{ color: '#06B6D4' }} />}
                      <span style={{ fontWeight: 600, color: '#E2E8F0' }}>
                        {isStaff ? u.role.replace('_', ' ') : 'Mobile App Member'}
                      </span>
                    </div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '2px' }}>
                      {isStaff ? u.venueAffiliation : `${u.city} Cluster`}
                    </div>
                  </td>

                  {/* Verification Badges */}
                  <td style={{ padding: '14px' }}>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem' }}>
                        <ShieldCheck size={14} style={{ color: 'var(--status-emerald)' }} />
                        <span style={{ color: '#A7F3D0' }}>Phone OTP Verified</span>
                      </div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem' }}>
                        {u.biometricVerified ? (
                          <>
                            <CheckCircle2 size={14} style={{ color: 'var(--status-emerald)' }} />
                            <span style={{ color: '#A7F3D0' }}>Biometric Liveness Active</span>
                          </>
                        ) : (
                          <>
                            <ShieldAlert size={14} style={{ color: 'var(--status-amber)' }} />
                            <span style={{ color: '#FCD34D' }}>Pending Selfie Scan</span>
                          </>
                        )}
                      </div>
                    </div>
                  </td>

                  {/* Trust Rating */}
                  <td style={{ padding: '14px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                      <div style={{ fontWeight: 800, fontSize: '0.95rem', color: u.trustScore >= 90 ? 'var(--status-emerald)' : u.trustScore >= 75 ? 'var(--status-amber)' : 'var(--status-rose)' }}>
                        {u.trustScore}
                      </div>
                      <span style={{ fontSize: '0.7rem', color: 'var(--text-dim)' }}>/100</span>
                    </div>
                  </td>

                  {/* In-Person Meetups */}
                  <td style={{ padding: '14px' }}>
                    <div style={{ fontWeight: 700 }}>
                      {u.completedMeetups} <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)', fontWeight: 400 }}>meetups</span>
                    </div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--brand-pink)' }}>
                      {u.matchRate}% mutual match
                    </div>
                  </td>

                  {/* Status */}
                  <td style={{ padding: '14px' }}>
                    <span className={`badge ${u.status === 'ACTIVE' ? 'badge-emerald' : u.status === 'FLAGGED' ? 'badge-amber' : 'badge-rose'}`}>
                      {u.status}
                    </span>
                  </td>

                  {/* Action */}
                  <td style={{ padding: '14px', textAlign: 'right' }}>
                    <button
                      onClick={() => setSelectedUser(u)}
                      className="btn-secondary"
                      style={{ padding: '6px 12px', fontSize: '0.75rem' }}
                    >
                      <Eye size={13} />
                      Inspect Profile
                    </button>
                  </td>

                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      {/* USER DETAIL INSPECTION SIDE DRAWER */}
      {selectedUser && (
        <div style={{
          position: 'fixed',
          top: 0,
          right: 0,
          width: '100%',
          maxWidth: '460px',
          height: '100vh',
          background: '#0d0617',
          borderLeft: '1px solid rgba(255, 90, 121, 0.3)',
          boxShadow: '-10px 0 50px rgba(0, 0, 0, 0.85)',
          zIndex: 9999,
          display: 'flex',
          flexDirection: 'column',
          overflowY: 'auto',
          animation: 'fadeIn 0.25s ease'
        }}>
          
          {/* Drawer Top Header */}
          <div style={{
            padding: '24px',
            borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center'
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <Users size={18} style={{ color: 'var(--brand-pink)' }} />
              <span style={{ fontWeight: 700, fontSize: '0.95rem' }}>User Profile Audit Inspector</span>
            </div>
            <button
              onClick={() => setSelectedUser(null)}
              style={{ background: 'transparent', border: 'none', color: 'var(--text-muted)', cursor: 'pointer' }}
            >
              <X size={20} />
            </button>
          </div>

          {/* Drawer Body */}
          <div style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '22px' }}>
            
            {/* User Identity Card */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
              <div style={{
                width: '60px',
                height: '60px',
                borderRadius: '50%',
                background: selectedUser.avatarBg,
                color: '#fff',
                fontSize: '1.4rem',
                fontWeight: 800,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                boxShadow: '0 0 20px rgba(168, 85, 247, 0.3)'
              }}>
                {selectedUser.name.charAt(0)}
              </div>
              <div>
                <h3 style={{ fontSize: '1.25rem', fontWeight: 800, color: 'var(--text-primary)' }}>
                  {selectedUser.name}
                </h3>
                <div style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
                  {selectedUser.profession} • {selectedUser.city}
                </div>
                <div style={{ fontSize: '0.75rem', fontFamily: 'var(--font-mono)', color: 'var(--text-dim)', marginTop: '2px' }}>
                  ID: {selectedUser.id}
                </div>
              </div>
            </div>

            {/* Status & Trust Summary */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div className="glass-panel" style={{ padding: '12px' }}>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Account Standing</div>
                <div style={{ marginTop: '4px' }}>
                  <span className={`badge ${selectedUser.status === 'ACTIVE' ? 'badge-emerald' : 'badge-rose'}`}>
                    {selectedUser.status}
                  </span>
                </div>
              </div>
              <div className="glass-panel" style={{ padding: '12px' }}>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Trust Score</div>
                <div style={{ fontSize: '1.1rem', fontWeight: 800, color: selectedUser.trustScore >= 90 ? 'var(--status-emerald)' : 'var(--status-amber)', marginTop: '2px' }}>
                  {selectedUser.trustScore} / 100
                </div>
              </div>
            </div>

            {/* Contact Details */}
            <div className="glass-panel" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '0.85rem' }}>
              <div style={{ fontWeight: 700, color: 'var(--text-primary)', marginBottom: '2px' }}>Account Credentials</div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--text-secondary)' }}>
                <Mail size={15} style={{ color: 'var(--text-dim)' }} />
                <span>{selectedUser.email}</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--text-secondary)' }}>
                <Phone size={15} style={{ color: 'var(--text-dim)' }} />
                <span>{selectedUser.phone}</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--text-secondary)' }}>
                <Calendar size={15} style={{ color: 'var(--text-dim)' }} />
                <span>Registered: {selectedUser.joinedDate}</span>
              </div>
            </div>

            {/* Trust & Verification Checklist */}
            <div className="glass-panel" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '10px' }}>
              <div style={{ fontWeight: 700, color: 'var(--text-primary)', fontSize: '0.85rem' }}>Identity Verification Integrity</div>
              
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.8rem' }}>
                <span style={{ color: 'var(--text-secondary)' }}>Single-Account Phone OTP:</span>
                <span className="badge badge-emerald">Verified (SMS OTP)</span>
              </div>

              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.8rem' }}>
                <span style={{ color: 'var(--text-secondary)' }}>Biometric Liveness Scan:</span>
                {selectedUser.biometricVerified ? (
                  <span className="badge badge-emerald">3D Face Scan Verified</span>
                ) : (
                  <button
                    onClick={() => verifyUserBiometrics(selectedUser.id)}
                    className="btn-primary"
                    style={{ fontSize: '0.7rem', padding: '3px 8px' }}
                  >
                    Force Manual Verify
                  </button>
                )}
              </div>

              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.8rem' }}>
                <span style={{ color: 'var(--text-secondary)' }}>Zero-Disk GPS Policy:</span>
                <span style={{ color: 'var(--status-emerald)', fontWeight: 600 }}>✓ Compliant (Memory Only)</span>
              </div>
            </div>

            {/* Vibe Tags */}
            <div>
              <div style={{ fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-muted)', marginBottom: '8px' }}>Active Vibe Interests</div>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                {selectedUser.vibeTags.map((v, i) => (
                  <span key={i} className="badge badge-purple" style={{ textTransform: 'none', fontSize: '0.75rem' }}>
                    {v}
                  </span>
                ))}
              </div>
            </div>

            {/* Account Moderation Actions */}
            <div style={{ marginTop: 'auto', display: 'flex', flexDirection: 'column', gap: '10px', paddingTop: '16px', borderTop: '1px solid rgba(255, 255, 255, 0.08)' }}>
              <button
                onClick={() => toggleUserStatus(selectedUser.id)}
                className={selectedUser.status === 'ACTIVE' ? 'btn-secondary' : 'btn-primary'}
                style={{
                  width: '100%',
                  padding: '12px',
                  fontSize: '0.85rem',
                  borderColor: selectedUser.status === 'ACTIVE' ? 'rgba(244, 63, 94, 0.4)' : undefined,
                  color: selectedUser.status === 'ACTIVE' ? '#FDA4AF' : undefined
                }}
              >
                {selectedUser.status === 'ACTIVE' ? (
                  <>
                    <Lock size={15} />
                    Suspend User Account
                  </>
                ) : (
                  <>
                    <CheckCircle2 size={15} />
                    Reactivate User Account
                  </>
                )}
              </button>

              <button
                onClick={() => alert(`Password reset link dispatched to ${selectedUser.email}`)}
                className="btn-ghost"
                style={{ fontSize: '0.8rem', justifyContent: 'center' }}
              >
                <RefreshCw size={14} />
                Send Secure Password Reset
              </button>
            </div>

          </div>
        </div>
      )}

    </div>
  );
}
