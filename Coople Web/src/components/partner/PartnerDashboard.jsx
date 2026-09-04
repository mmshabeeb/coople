import React, { useState } from 'react';
import { 
  Building2, Users, Radio, CheckCircle, Gift, MapPin, 
  Layers, BarChart3, Tag, KeyRound, Sparkles, Shield, ArrowUpRight,
  Clock, DollarSign
} from 'lucide-react';
import GeofenceBoundaryEditor from './GeofenceBoundaryEditor';
import FootfallAnalytics from './FootfallAnalytics';
import PerksAndOffers from './PerksAndOffers';
import StaffVerificationTool from './StaffVerificationTool';
import OperatingHoursAndBlackout from './OperatingHoursAndBlackout';
import SettlementAndBilling from './SettlementAndBilling';
import { useAuth } from '../../context/AuthContext';

export default function PartnerDashboard({ onSimulateUserArrival }) {
  const { user } = useAuth();
  const isFloorStaff = user?.role === 'FLOOR_STAFF';

  // If floor staff, default to 'staff' subtab
  const [activeSubTab, setActiveSubTab] = useState(isFloorStaff ? 'staff' : 'overview');
  
  // Live simulated venue state
  const [venueStats, setVenueStats] = useState({
    name: user?.venueName || "The Roastery & Artisan Lab",
    city: "Kozhikode Flagship",
    arrivedUsers: 6,
    activeInteractions: 2, // 2 pairs in 15-min lockout
    completedToday: 14,
    perkRedemptions: 9,
    maxConcurrentPairs: 10,
    currentPerk: "15% flat off table bill on artisan brews"
  });

  const capacityPct = Math.round((venueStats.activeInteractions / venueStats.maxConcurrentPairs) * 100);

  const triggerMockArrival = () => {
    setVenueStats(prev => ({
      ...prev,
      arrivedUsers: prev.arrivedUsers + 1
    }));
    if (onSimulateUserArrival) {
      onSimulateUserArrival();
    }
  };

  // Define tabs available based on role
  const allTabs = [
    { id: 'overview', label: 'Live Telemetry & Feed', icon: BarChart3, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'geofence', label: 'Geofence Boundary Editor', icon: Layers, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'analytics', label: 'Hourly Footfall Analytics', icon: Users, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'hours', label: 'Hours & Blackout Controls', icon: Clock, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'perks', label: 'Perks & Flash Scheduler', icon: Tag, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'billing', label: 'Settlement & Billing', icon: DollarSign, roles: ['SUPER_ADMIN', 'VENUE_MANAGER'] },
    { id: 'staff', label: 'Staff Floor Verification', icon: KeyRound, roles: ['SUPER_ADMIN', 'VENUE_MANAGER', 'FLOOR_STAFF'] }
  ];

  const visibleTabs = allTabs.filter(tab => !user?.role || tab.roles.includes(user.role));

  return (
    <div style={{ maxWidth: '1280px', margin: '0 auto', padding: '24px', display: 'flex', flexDirection: 'column', gap: '28px' }}>
      
      {/* Venue Overview Banner */}
      <div className="glass-panel" style={{
        padding: '28px',
        position: 'relative',
        overflow: 'hidden',
        background: 'linear-gradient(135deg, rgba(30, 15, 48, 0.9) 0%, rgba(14, 7, 26, 0.95) 100%)',
        border: '1px solid rgba(255, 90, 121, 0.2)'
      }}>
        {/* Ambient background glow */}
        <div style={{
          position: 'absolute',
          top: '-40%',
          right: '-10%',
          width: '400px',
          height: '400px',
          borderRadius: '50%',
          background: 'radial-gradient(circle, rgba(168, 85, 247, 0.22) 0%, transparent 70%)',
          pointerEvents: 'none'
        }} />

        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '20px', position: 'relative', zIndex: 2 }}>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '8px' }}>
              <span className="badge badge-emerald">Verified Coople Hotspot</span>
              <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)' }}>ID: ven_cafe_koz_014</span>
              {user && (
                <span className="badge badge-purple" style={{ fontSize: '0.75rem' }}>
                  Logged in as: {user.roleTitle}
                </span>
              )}
            </div>
            <h1 style={{ fontSize: '2rem', fontWeight: 800, letterSpacing: '-0.02em', color: 'var(--text-primary)' }}>
              {venueStats.name}
            </h1>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.95rem', marginTop: '4px', display: 'flex', alignItems: 'center', gap: '6px' }}>
              <MapPin size={16} style={{ color: 'var(--brand-pink)' }} />
              Beach Road Cultural District, {venueStats.city} • Open until 11:00 PM
            </p>
          </div>

          {!isFloorStaff && (
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <button
                onClick={triggerMockArrival}
                className="btn-secondary"
                style={{ fontSize: '0.85rem' }}
                title="Simulate a new user crossing the macro geofence"
              >
                <Radio size={15} style={{ color: '#06B6D4' }} />
                Simulate Macro Geofence Arrival
              </button>
              <button
                onClick={() => setActiveSubTab('perks')}
                className="btn-primary"
                style={{ fontSize: '0.85rem' }}
              >
                <Tag size={15} />
                Boost Off-Peak Traffic
              </button>
            </div>
          )}
        </div>

        {/* Live Operational Metrics Ribbon (Only shown to Managers/Admins) */}
        {!isFloorStaff && (
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
            gap: '16px',
            marginTop: '28px',
            paddingTop: '20px',
            borderTop: '1px solid rgba(255, 255, 255, 0.08)'
          }}>
            <div>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Tier 1: Arrived Users</div>
              <div style={{ fontSize: '1.6rem', fontWeight: 700, color: '#06B6D4', marginTop: '4px' }}>
                {venueStats.arrivedUsers} <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)', fontWeight: 400 }}>Inside Geofence</span>
              </div>
            </div>

            <div>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Tier 2: Active 15-Min Buffers</div>
              <div style={{ fontSize: '1.6rem', fontWeight: 700, color: 'var(--brand-pink)', marginTop: '4px' }}>
                {venueStats.activeInteractions} <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)', fontWeight: 400 }}>Pairs In-Person</span>
              </div>
            </div>

            <div>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Capacity Utilization</div>
              <div style={{ fontSize: '1.6rem', fontWeight: 700, color: 'var(--status-emerald)', marginTop: '4px' }}>
                {capacityPct}% <span style={{ fontSize: '0.8rem', color: 'var(--text-dim)', fontWeight: 400 }}>({venueStats.activeInteractions}/{venueStats.maxConcurrentPairs} pairs)</span>
              </div>
            </div>

            <div>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Completed Meetups Today</div>
              <div style={{ fontSize: '1.6rem', fontWeight: 700, color: '#C084FC', marginTop: '4px' }}>
                {venueStats.completedToday}
              </div>
            </div>

            <div>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Flash Perk Redemptions</div>
              <div style={{ fontSize: '1.6rem', fontWeight: 700, color: 'var(--status-amber)', marginTop: '4px' }}>
                {venueStats.perkRedemptions}
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Sub-Navigation Tabs */}
      <div style={{
        display: 'flex',
        borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
        gap: '24px',
        overflowX: 'auto',
        paddingBottom: '2px'
      }}>
        {visibleTabs.map(tab => {
          const Icon = tab.icon;
          const isActive = activeSubTab === tab.id;
          return (
            <button
              key={tab.id}
              onClick={() => setActiveSubTab(tab.id)}
              style={{
                background: 'transparent',
                border: 'none',
                borderBottom: isActive ? '2px solid var(--brand-pink)' : '2px solid transparent',
                color: isActive ? 'var(--text-primary)' : 'var(--text-muted)',
                fontWeight: isActive ? 600 : 500,
                fontSize: '0.9rem',
                fontFamily: 'var(--font-sans)',
                padding: '10px 4px',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                transition: 'all 0.2s ease',
                whiteSpace: 'nowrap'
              }}
            >
              <Icon size={16} style={{ color: isActive ? 'var(--brand-pink)' : 'inherit' }} />
              {tab.label}
            </button>
          );
        })}
      </div>

      {/* Tab Contents */}
      {activeSubTab === 'overview' && (
        <div style={{ display: 'grid', gridTemplateColumns: 'minmax(400px, 1.3fr) minmax(300px, 1fr)', gap: '24px' }}>
          
          {/* Active Tables Floor Live View */}
          <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <div>
                <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Real-Time Table Activity</h3>
                <p style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>
                  Active pairings seated within the calibrated sub-3m BLE perimeter.
                </p>
              </div>
              <span className="badge badge-emerald">2 Active Sessions</span>
            </div>

            {/* Active Session Cards */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              <div style={{
                background: 'rgba(255, 255, 255, 0.03)',
                border: '1px solid rgba(255, 90, 121, 0.25)',
                borderRadius: 'var(--radius-md)',
                padding: '16px',
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center'
              }}>
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <span style={{ fontWeight: 700, color: 'var(--text-primary)' }}>Table Cluster B (Lounge)</span>
                    <span className="badge badge-rose" style={{ fontSize: '0.7rem' }}>Lockout Active</span>
                  </div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px' }}>
                    Anonymized Session #8f92_ab3 • Sub-3m RSSI: -64 dBm (P2P BLE)
                  </div>
                </div>
                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontFamily: 'var(--font-mono)', color: 'var(--brand-pink)', fontWeight: 700, fontSize: '1.1rem' }}>
                    09:42 left
                  </div>
                  <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>15-min human buffer</div>
                </div>
              </div>

              <div style={{
                background: 'rgba(255, 255, 255, 0.03)',
                border: '1px solid rgba(168, 85, 247, 0.25)',
                borderRadius: 'var(--radius-md)',
                padding: '16px',
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center'
              }}>
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <span style={{ fontWeight: 700, color: 'var(--text-primary)' }}>Table Cluster A (Espresso Bar)</span>
                    <span className="badge badge-purple" style={{ fontSize: '0.7rem' }}>Lockout Active</span>
                  </div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px' }}>
                    Anonymized Session #3c17_fa1 • Sub-3m RSSI: -61 dBm (P2P BLE)
                  </div>
                </div>
                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontFamily: 'var(--font-mono)', color: '#A855F7', fontWeight: 700, fontSize: '1.1rem' }}>
                    03:15 left
                  </div>
                  <div style={{ fontSize: '0.75rem', color: 'var(--text-dim)' }}>15-min human buffer</div>
                </div>
              </div>
            </div>

            {/* Quick Live Logs */}
            <div style={{
              background: '#07030c',
              border: '1px solid rgba(255, 255, 255, 0.08)',
              borderRadius: 'var(--radius-md)',
              padding: '14px',
              fontFamily: 'var(--font-mono)',
              fontSize: '0.75rem',
              color: 'var(--text-muted)',
              display: 'flex',
              flexDirection: 'column',
              gap: '6px'
            }}>
              <div>[18:42:10] VENUE_ARRIVED: User device passed 50m geofence polygon threshold.</div>
              <div>[18:42:15] P2P_BLE: Pair session token issued. RSSI -63 dBm sustained for 5.0s.</div>
              <div>[18:42:20] PROXIMITY_VERIFIED: 15-min digital lockout buffer triggered for Pair #8f92.</div>
            </div>
          </div>

          {/* Quick Management Actions & Rules */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div className="glass-panel" style={{ padding: '24px' }}>
              <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginBottom: '12px' }}>
                Operational Safeguards
              </h3>
              <ul style={{ display: 'flex', flexDirection: 'column', gap: '12px', fontSize: '0.85rem', color: 'var(--text-secondary)', listStyle: 'none' }}>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <Shield size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Zero Hardware Burden:</strong> No physical iBeacons needed on ceilings. Operates entirely through user device BLE and venue geofence.</span>
                </li>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <Shield size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Double-Blind Privacy:</strong> If either party passes, no negative signal is emitted to the venue or the guest.</span>
                </li>
                <li style={{ display: 'flex', gap: '10px' }}>
                  <Shield size={16} style={{ color: 'var(--status-emerald)', flexShrink: 0, marginTop: '2px' }} />
                  <span><strong>Floor Staff Assist:</strong> Use the PIN/QR verification tool if a guest table has Bluetooth permissions turned off.</span>
                </li>
              </ul>
            </div>

            <div className="glass-panel" style={{ padding: '24px', background: 'rgba(255, 90, 121, 0.05)', border: '1px solid rgba(255, 90, 121, 0.2)' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px', color: 'var(--brand-pink)', fontWeight: 700, fontSize: '0.9rem' }}>
                <Sparkles size={16} />
                Peak Hour Blackout Protected
              </div>
              <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginTop: '6px' }}>
                Configure dinner rush blackout windows in the Hours & Blackout Controls tab to automatically pause Coople invitations during high-demand restaurant rushes.
              </p>
            </div>
          </div>

        </div>
      )}

      {activeSubTab === 'geofence' && <GeofenceBoundaryEditor venue={venueStats} />}
      {activeSubTab === 'analytics' && <FootfallAnalytics />}
      {activeSubTab === 'hours' && <OperatingHoursAndBlackout />}
      {activeSubTab === 'perks' && <PerksAndOffers />}
      {activeSubTab === 'billing' && <SettlementAndBilling venue={venueStats} />}
      {activeSubTab === 'staff' && <StaffVerificationTool />}

    </div>
  );
}
