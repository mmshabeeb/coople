import React, { useState } from 'react';
import { 
  Building2, Users, CheckCircle2, XCircle, DollarSign, 
  MapPin, Shield, Radio, Search, Filter, ArrowUpRight, Eye,
  BarChart3, Store, ClipboardCheck, CreditCard, ChevronRight,
  TrendingUp, Settings
} from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import UsersManagement from './UsersManagement';

export default function SuperAdminDashboard({ onInspectVenue }) {
  const { user } = useAuth();
  
  // Side Panel Navigation State
  // 'overview', 'users', 'venues', 'approvals', 'billing'
  const [activeAdminTab, setActiveAdminTab] = useState('users'); // Defaulting to users as requested
  const [searchTerm, setSearchTerm] = useState('');

  // Pending merchant applications
  const [pendingApplications, setPendingApplications] = useState([
    {
      id: 'app_901',
      businessName: 'Third Wave Artisan Lounge',
      category: 'Specialty Coffee & Workspace',
      city: 'Bangalore Indiranagar',
      gstNumber: '29ABCDE1234F1Z5',
      managerEmail: 'nikhil@thirdwave.in',
      phone: '+91 98450 11223',
      requestedArea: '480 m²',
      submittedAt: 'Today, 2:15 PM'
    },
    {
      id: 'app_902',
      businessName: 'The Green Room Books & Brews',
      category: 'Urban Book Lounge',
      city: 'Kochi Fort Hub',
      gstNumber: '32FGHIJ5678K2Z9',
      managerEmail: 'meera@greenroom.co',
      phone: '+91 94471 99887',
      requestedArea: '320 m²',
      submittedAt: 'Yesterday, 6:40 PM'
    }
  ]);

  // Active verified venues
  const [activeVenues, setActiveVenues] = useState([
    {
      id: 'ven_cafe_koz_014',
      name: 'The Roastery & Artisan Lab',
      city: 'Kozhikode Beach Rd',
      activePairs: 2,
      capacityPct: 42,
      todayCompleted: 14,
      monthlyRevenue: '$412.50',
      status: 'ACTIVE_CERTIFIED'
    },
    {
      id: 'ven_blr_002',
      name: 'Subculture Cafe & Roasters',
      city: 'Bangalore Koramangala',
      activePairs: 4,
      capacityPct: 65,
      todayCompleted: 22,
      monthlyRevenue: '$618.00',
      status: 'ACTIVE_CERTIFIED'
    },
    {
      id: 'ven_mum_007',
      name: 'Monologue Literary Lounge',
      city: 'Mumbai Bandra West',
      activePairs: 3,
      capacityPct: 50,
      todayCompleted: 18,
      monthlyRevenue: '$524.25',
      status: 'ACTIVE_CERTIFIED'
    }
  ]);

  const handleApprove = (appId) => {
    const app = pendingApplications.find(a => a.id === appId);
    if (!app) return;

    setActiveVenues(prev => [
      ...prev,
      {
        id: `ven_${Math.random().toString(36).substring(2, 7)}`,
        name: app.businessName,
        city: app.city,
        activePairs: 0,
        capacityPct: 0,
        todayCompleted: 0,
        monthlyRevenue: '$199.00',
        status: 'ACTIVE_CERTIFIED'
      }
    ]);

    setPendingApplications(prev => prev.filter(a => a.id !== appId));
  };

  const handleReject = (appId) => {
    setPendingApplications(prev => prev.filter(a => a.id !== appId));
  };

  // Sidebar navigation menu options
  const sidebarItems = [
    { id: 'overview', label: 'Platform Overview', icon: BarChart3 },
    { id: 'users', label: 'Users Management', icon: Users, badge: '8 Accounts' },
    { id: 'venues', label: 'Partner Venues', icon: Store, badge: `${activeVenues.length + 21}` },
    { id: 'approvals', label: 'Merchant Approvals', icon: ClipboardCheck, badge: pendingApplications.length > 0 ? `${pendingApplications.length}` : null, badgeColor: 'badge-amber' },
    { id: 'billing', label: 'Platform Revenue & Billing', icon: CreditCard }
  ];

  return (
    <div style={{
      maxWidth: '1440px',
      margin: '0 auto',
      padding: '24px',
      display: 'grid',
      gridTemplateColumns: '260px 1fr',
      gap: '28px',
      alignItems: 'start'
    }}>
      
      {/* ========================================================================= */}
      {/* SIDE PANEL (SIDEBAR NAVIGATION) */}
      {/* ========================================================================= */}
      <aside className="glass-panel" style={{
        padding: '20px 14px',
        position: 'sticky',
        top: '80px',
        display: 'flex',
        flexDirection: 'column',
        gap: '20px',
        background: 'rgba(18, 9, 32, 0.75)'
      }}>
        {/* Sidebar Header */}
        <div style={{ padding: '0 10px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span className="badge badge-purple" style={{ fontSize: '0.7rem' }}>HQ Console</span>
          </div>
          <h3 style={{ fontSize: '1.1rem', fontWeight: 800, marginTop: '6px', color: 'var(--text-primary)' }}>
            Admin Control
          </h3>
          <p style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
            Multi-Tenant Governance
          </p>
        </div>

        <div style={{ height: '1px', background: 'rgba(255, 255, 255, 0.08)' }} />

        {/* Sidebar Menu Items */}
        <nav style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
          {sidebarItems.map(item => {
            const Icon = item.icon;
            const isActive = activeAdminTab === item.id;

            return (
              <button
                key={item.id}
                onClick={() => setActiveAdminTab(item.id)}
                style={{
                  width: '100%',
                  padding: '10px 12px',
                  borderRadius: 'var(--radius-md)',
                  border: 'none',
                  background: isActive ? 'var(--brand-gradient)' : 'transparent',
                  color: isActive ? '#FFFFFF' : 'var(--text-secondary)',
                  fontWeight: isActive ? 700 : 500,
                  fontSize: '0.85rem',
                  fontFamily: 'var(--font-sans)',
                  cursor: 'pointer',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  transition: 'all 0.15s ease',
                  boxShadow: isActive ? '0 4px 14px rgba(255, 90, 121, 0.35)' : 'none'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                  <Icon size={16} style={{ color: isActive ? '#FFFFFF' : 'var(--text-dim)' }} />
                  <span>{item.label}</span>
                </div>

                {item.badge && (
                  <span className={`badge ${isActive ? 'badge-purple' : item.badgeColor || 'badge-purple'}`} style={{
                    fontSize: '0.65rem',
                    padding: '2px 6px',
                    background: isActive ? 'rgba(255, 255, 255, 0.25)' : undefined,
                    color: isActive ? '#FFFFFF' : undefined
                  }}>
                    {item.badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        {/* Sidebar Footnote Info */}
        <div style={{
          marginTop: 'auto',
          padding: '14px 10px 4px',
          borderTop: '1px solid rgba(255, 255, 255, 0.06)',
          fontSize: '0.75rem',
          color: 'var(--text-dim)'
        }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--status-emerald)', fontWeight: 600 }}>
            <span style={{ width: '6px', height: '6px', borderRadius: '50%', background: 'var(--status-emerald)' }} />
            <span>BLE Mesh: 24 Nodes</span>
          </div>
          <div style={{ marginTop: '4px' }}>Coople v2.4 Platform HQ</div>
        </div>
      </aside>

      {/* ========================================================================= */}
      {/* MAIN CONTENT WORKSPACE */}
      {/* ========================================================================= */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', minWidth: 0 }}>
        
        {/* USERS MANAGEMENT TAB */}
        {activeAdminTab === 'users' && (
          <UsersManagement />
        )}

        {/* OVERVIEW & METRICS TAB */}
        {activeAdminTab === 'overview' && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
            
            {/* Banner */}
            <div className="glass-panel" style={{
              padding: '28px',
              background: 'linear-gradient(135deg, rgba(38, 16, 64, 0.9) 0%, rgba(14, 6, 26, 0.95) 100%)',
              border: '1px solid rgba(168, 85, 247, 0.3)',
              position: 'relative',
              overflow: 'hidden'
            }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '16px' }}>
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
                    <span className="badge badge-purple">Global Telemetry Hub</span>
                    <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)' }}>Real-World Social Network</span>
                  </div>
                  <h1 style={{ fontSize: '1.8rem', fontWeight: 800, color: 'var(--text-primary)' }}>
                    Network Overview & Footfall
                  </h1>
                  <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
                    Tracking real-world check-ins across 24 verified partner cafes in 3 metro hubs.
                  </p>
                </div>

                <button onClick={() => setActiveAdminTab('users')} className="btn-primary" style={{ fontSize: '0.85rem' }}>
                  <Users size={15} />
                  Manage All Users →
                </button>
              </div>

              {/* KPI Cards */}
              <div style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
                gap: '16px',
                marginTop: '24px',
                paddingTop: '20px',
                borderTop: '1px solid rgba(255, 255, 255, 0.08)'
              }}>
                <div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Certified Partner Venues</div>
                  <div style={{ fontSize: '1.7rem', fontWeight: 800, color: 'var(--brand-pink)', marginTop: '4px' }}>
                    {activeVenues.length + 21} <span style={{ fontSize: '0.75rem', color: 'var(--status-emerald)' }}>+4 this mo</span>
                  </div>
                </div>

                <div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Verified Meetups (MTD)</div>
                  <div style={{ fontSize: '1.7rem', fontWeight: 800, color: '#06B6D4', marginTop: '4px' }}>
                    1,482 <span style={{ fontSize: '0.75rem', color: 'var(--status-emerald)' }}>94.1% buffer</span>
                  </div>
                </div>

                <div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Platform Revenue (MTD)</div>
                  <div style={{ fontSize: '1.7rem', fontWeight: 800, color: 'var(--status-emerald)', marginTop: '4px' }}>
                    $4,890 <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>($0.75/arr + SaaS)</span>
                  </div>
                </div>

                <div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Sub-3m BLE Accuracy</div>
                  <div style={{ fontSize: '1.7rem', fontWeight: 800, color: '#C084FC', marginTop: '4px' }}>
                    98.4% <span style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>verified</span>
                  </div>
                </div>
              </div>
            </div>

            {/* Quick Links */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
              <div 
                className="glass-panel" 
                style={{ padding: '20px', cursor: 'pointer' }}
                onClick={() => setActiveAdminTab('approvals')}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <ClipboardCheck size={20} style={{ color: 'var(--status-amber)' }} />
                    <span style={{ fontWeight: 700 }}>Pending Merchant Registrations</span>
                  </div>
                  <span className="badge badge-amber">{pendingApplications.length} Pending</span>
                </div>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '8px' }}>
                  Review new cafe applications, commercial premises area, and tax ID credentials.
                </p>
              </div>

              <div 
                className="glass-panel" 
                style={{ padding: '20px', cursor: 'pointer' }}
                onClick={() => setActiveAdminTab('venues')}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <Store size={20} style={{ color: 'var(--brand-pink)' }} />
                    <span style={{ fontWeight: 700 }}>Certified Partner Venues Directory</span>
                  </div>
                  <span className="badge badge-emerald">{activeVenues.length + 21} Active</span>
                </div>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '8px' }}>
                  Inspect live capacity, footfall metrics, and individual cafe dashboards.
                </p>
              </div>
            </div>

          </div>
        )}

        {/* PARTNER VENUES DIRECTORY TAB */}
        {activeAdminTab === 'venues' && (
          <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
              <div>
                <h2 style={{ fontSize: '1.25rem', fontWeight: 700 }}>Certified Partner Venues Directory</h2>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '2px' }}>
                  Active geofences currently published to the Coople mobile discovery feed.
                </p>
              </div>

              <div style={{ position: 'relative', width: '280px' }}>
                <Search size={15} style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-dim)' }} />
                <input
                  type="text"
                  placeholder="Search venue or city..."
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
            </div>

            <div style={{ overflowX: 'auto' }}>
              <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
                <thead>
                  <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.1)', textAlign: 'left', color: 'var(--text-muted)' }}>
                    <th style={{ padding: '10px 12px' }}>Venue ID & Name</th>
                    <th style={{ padding: '10px 12px' }}>Location</th>
                    <th style={{ padding: '10px 12px' }}>Live Capacity</th>
                    <th style={{ padding: '10px 12px' }}>Today Meetups</th>
                    <th style={{ padding: '10px 12px' }}>Monthly Billings</th>
                    <th style={{ padding: '10px 12px' }}>Status</th>
                    <th style={{ padding: '10px 12px', textAlign: 'right' }}>Operations</th>
                  </tr>
                </thead>
                <tbody>
                  {activeVenues
                    .filter(v => v.name.toLowerCase().includes(searchTerm.toLowerCase()) || v.city.toLowerCase().includes(searchTerm.toLowerCase()))
                    .map(v => (
                      <tr key={v.id} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.04)' }}>
                        <td style={{ padding: '14px 12px' }}>
                          <div style={{ fontWeight: 700, color: 'var(--text-primary)' }}>{v.name}</div>
                          <div style={{ fontSize: '0.75rem', fontFamily: 'var(--font-mono)', color: 'var(--text-dim)' }}>{v.id}</div>
                        </td>
                        <td style={{ padding: '14px 12px', color: 'var(--text-secondary)' }}>
                          {v.city}
                        </td>
                        <td style={{ padding: '14px 12px' }}>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                            <span style={{ fontWeight: 700, color: 'var(--brand-pink)' }}>{v.activePairs} pairs</span>
                            <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>({v.capacityPct}%)</span>
                          </div>
                        </td>
                        <td style={{ padding: '14px 12px', fontWeight: 600 }}>
                          {v.todayCompleted}
                        </td>
                        <td style={{ padding: '14px 12px', fontWeight: 700, color: 'var(--status-emerald)' }}>
                          {v.monthlyRevenue}
                        </td>
                        <td style={{ padding: '14px 12px' }}>
                          <span className="badge badge-emerald" style={{ fontSize: '0.7rem' }}>
                            Certified
                          </span>
                        </td>
                        <td style={{ padding: '14px 12px', textAlign: 'right' }}>
                          <button
                            onClick={() => onInspectVenue && onInspectVenue(v.id)}
                            className="btn-secondary"
                            style={{ padding: '6px 12px', fontSize: '0.75rem' }}
                          >
                            <Eye size={13} />
                            Inspect Venue Portal
                          </button>
                        </td>
                      </tr>
                    ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* MERCHANT APPROVALS TAB */}
        {activeAdminTab === 'approvals' && (
          <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <Building2 size={20} style={{ color: 'var(--brand-pink)' }} />
                  <h2 style={{ fontSize: '1.25rem', fontWeight: 700 }}>Merchant Partner Registration Pipeline</h2>
                </div>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '2px' }}>
                  Review business tax verification, commercial footprint feasibility, and grant geofence licenses.
                </p>
              </div>
              <span className="badge badge-amber">{pendingApplications.length} Pending Review</span>
            </div>

            {pendingApplications.length > 0 ? (
              <div style={{ overflowX: 'auto' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
                  <thead>
                    <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.1)', textAlign: 'left', color: 'var(--text-muted)' }}>
                      <th style={{ padding: '10px 12px' }}>Business Establishment</th>
                      <th style={{ padding: '10px 12px' }}>Category & City</th>
                      <th style={{ padding: '10px 12px' }}>GST / Tax ID</th>
                      <th style={{ padding: '10px 12px' }}>Premises Area</th>
                      <th style={{ padding: '10px 12px' }}>Manager Credentials</th>
                      <th style={{ padding: '10px 12px', textAlign: 'right' }}>Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {pendingApplications.map(app => (
                      <tr key={app.id} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.05)' }}>
                        <td style={{ padding: '14px 12px', fontWeight: 700, color: 'var(--text-primary)' }}>
                          {app.businessName}
                        </td>
                        <td style={{ padding: '14px 12px', color: 'var(--text-secondary)' }}>
                          <div>{app.category}</div>
                          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>{app.city}</div>
                        </td>
                        <td style={{ padding: '14px 12px', fontFamily: 'var(--font-mono)', color: '#A7F3D0' }}>
                          {app.gstNumber}
                        </td>
                        <td style={{ padding: '14px 12px', color: 'var(--text-secondary)' }}>
                          {app.requestedArea}
                        </td>
                        <td style={{ padding: '14px 12px', fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                          <div>{app.managerEmail}</div>
                          <div>{app.phone}</div>
                        </td>
                        <td style={{ padding: '14px 12px', textAlign: 'right' }}>
                          <div style={{ display: 'inline-flex', gap: '8px' }}>
                            <button
                              onClick={() => handleApprove(app.id)}
                              className="btn-primary"
                              style={{ padding: '6px 12px', fontSize: '0.75rem' }}
                            >
                              <CheckCircle2 size={13} />
                              Approve & License
                            </button>
                            <button
                              onClick={() => handleReject(app.id)}
                              className="btn-secondary"
                              style={{ padding: '6px 10px', fontSize: '0.75rem' }}
                            >
                              <XCircle size={13} />
                              Reject
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            ) : (
              <div style={{ textAlign: 'center', padding: '30px 20px', color: 'var(--text-muted)' }}>
                <CheckCircle2 size={36} style={{ color: 'var(--status-emerald)', margin: '0 auto 10px' }} />
                <div style={{ fontWeight: 600 }}>All Merchant Applications Reviewed</div>
              </div>
            )}
          </div>
        )}

        {/* PLATFORM BILLING TAB */}
        {activeAdminTab === 'billing' && (
          <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
            <div>
              <h2 style={{ fontSize: '1.25rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '8px' }}>
                <CreditCard size={20} style={{ color: 'var(--status-emerald)' }} />
                Platform Footfall Revenue & Settlements
              </h2>
              <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)', marginTop: '2px' }}>
                Aggregated revenue generated from partner subscription tiers ($199/mo) and verified arrival monetization ($0.75/handshake).
              </p>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: '16px' }}>
              <div className="glass-panel" style={{ padding: '18px' }}>
                <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>SaaS Subscriptions MTD</div>
                <div style={{ fontSize: '1.6rem', fontWeight: 800, color: 'var(--text-primary)', marginTop: '4px' }}>
                  $4,776.00
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)', marginTop: '2px' }}>24 active merchant accounts</div>
              </div>

              <div className="glass-panel" style={{ padding: '18px' }}>
                <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Footfall Commissions MTD</div>
                <div style={{ fontSize: '1.6rem', fontWeight: 800, color: 'var(--brand-pink)', marginTop: '4px' }}>
                  $1,111.50
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)', marginTop: '2px' }}>1,482 verified arrivals @ $0.75</div>
              </div>

              <div className="glass-panel" style={{ padding: '18px' }}>
                <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Total Net Revenue</div>
                <div style={{ fontSize: '1.6rem', fontWeight: 800, color: 'var(--status-emerald)', marginTop: '4px' }}>
                  $5,887.50
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)', marginTop: '2px' }}>+22.4% MoM growth</div>
              </div>
            </div>
          </div>
        )}

      </div>

    </div>
  );
}
