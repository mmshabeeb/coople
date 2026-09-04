import React, { useState } from 'react';
import { BarChart3, TrendingUp, ShieldCheck, Clock, Users, ArrowUpRight, Filter, AlertCircle } from 'lucide-react';

export default function FootfallAnalytics() {
  const [timeFilter, setTimeFilter] = useState('today');

  // Hourly simulated telemetry data
  const hourlyData = [
    { hour: '10:00', arrivals: 4, handshakes: 2, completed: 2 },
    { hour: '11:00', arrivals: 6, handshakes: 4, completed: 4 },
    { hour: '12:00', arrivals: 8, handshakes: 6, completed: 6 },
    { hour: '13:00', arrivals: 5, handshakes: 3, completed: 3 },
    { hour: '14:00', arrivals: 2, handshakes: 1, completed: 1 }, // Off-peak slow window
    { hour: '15:00', arrivals: 3, handshakes: 2, completed: 2 }, // Off-peak slow window
    { hour: '16:00', arrivals: 3, handshakes: 2, completed: 2 }, // Off-peak slow window
    { hour: '17:00', arrivals: 11, handshakes: 8, completed: 7 }, // Surge
    { hour: '18:00', arrivals: 14, handshakes: 10, completed: 10 },
    { hour: '19:00', arrivals: 12, handshakes: 8, completed: 8 },
    { hour: '20:00', arrivals: 9, handshakes: 6, completed: 6 }
  ];

  // Privacy-preserving session feed (ZERO PII, only anonymized sessions)
  const recentSessions = [
    { id: 'sess_8f92_ab3', time: '18:42', vector: 'P2P_BLE', rssi: '-63 dBm', duration: '15m (Completed)', status: 'COMPLETED_BUFFER' },
    { id: 'sess_3c17_fa1', time: '18:31', vector: 'P2P_BLE', rssi: '-66 dBm', duration: '15m (Completed)', status: 'COMPLETED_BUFFER' },
    { id: 'sess_5e80_29b', time: '18:55', vector: 'OPTICAL_PIN', rssi: 'N/A (Optical)', duration: '11m 40s (Active)', status: 'ACTIVE_BUFFER' },
    { id: 'sess_1a44_cc9', time: '19:04', vector: 'P2P_BLE', rssi: '-59 dBm', duration: '03m 15s (Active)', status: 'ACTIVE_BUFFER' },
    { id: 'sess_99d1_ee0', time: '17:50', vector: 'P2P_BLE', rssi: '-65 dBm', duration: '15m (Completed)', status: 'COMPLETED_BUFFER' }
  ];

  const maxVal = Math.max(...hourlyData.map(d => d.arrivals));

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Header & Filter */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
            <BarChart3 style={{ color: 'var(--brand-purple)' }} size={24} />
            Footfall & Interaction Telemetry
          </h2>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
            Privacy-preserving conversion metrics: Macro Arrivals → Sub-3m Handshakes → Completed 15-min buffers.
          </p>
        </div>

        <div style={{ display: 'flex', gap: '8px' }}>
          {['today', 'this_week', 'this_month'].map(period => (
            <button
              key={period}
              onClick={() => setTimeFilter(period)}
              className={timeFilter === period ? 'btn-primary' : 'btn-secondary'}
              style={{ fontSize: '0.8rem', padding: '6px 14px', textTransform: 'capitalize' }}
            >
              {period.replace('_', ' ')}
            </button>
          ))}
        </div>
      </div>

      {/* Top Conversion Funnel Cards */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))', gap: '16px' }}>
        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Tier 1: Macro Arrivals</span>
            <span style={{ color: '#06B6D4' }}>Geofence Trigger</span>
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, marginTop: '8px', color: 'var(--text-primary)' }}>
            77 <span style={{ fontSize: '0.9rem', fontWeight: 500, color: 'var(--status-emerald)' }}>+18% vs avg</span>
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Users who triggered `VENUE_ARRIVED` boundary
          </div>
        </div>

        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Tier 2: BLE Handshakes</span>
            <span style={{ color: 'var(--brand-pink)' }}>≤ 3m Confirmed</span>
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, marginTop: '8px', color: 'var(--text-primary)' }}>
            52 <span style={{ fontSize: '0.9rem', fontWeight: 500, color: 'var(--status-emerald)' }}>67.5% conversion</span>
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Physical proximity validated table-side
          </div>
        </div>

        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-muted)', fontSize: '0.85rem' }}>
            <span>Completed Interactions</span>
            <span style={{ color: '#A855F7' }}>15-min Buffer Met</span>
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, marginTop: '8px', color: 'var(--text-primary)' }}>
            49 <span style={{ fontSize: '0.9rem', fontWeight: 500, color: 'var(--status-emerald)' }}>94.2% completion</span>
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Pairs who engaged for full in-person lockout
          </div>
        </div>
      </div>

      {/* Hourly Trend Chart */}
      <div className="glass-panel" style={{ padding: '24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px', flexWrap: 'wrap', gap: '12px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
            <span style={{ fontWeight: 700, fontSize: '1.05rem' }}>Hourly Conversion Distribution</span>
            {/* Legend */}
            <div style={{ display: 'flex', gap: '16px', fontSize: '0.8rem' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <span style={{ width: '12px', height: '12px', borderRadius: '3px', background: 'rgba(6, 182, 212, 0.7)' }} />
                <span>Macro Arrivals</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <span style={{ width: '12px', height: '12px', borderRadius: '3px', background: 'var(--brand-pink)' }} />
                <span>BLE Handshakes</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <span style={{ width: '12px', height: '12px', borderRadius: '3px', background: 'var(--brand-purple)' }} />
                <span>Completed Meetups</span>
              </div>
            </div>
          </div>

          {/* Off-peak optimization badge */}
          <div style={{
            background: 'rgba(245, 158, 11, 0.12)',
            border: '1px solid rgba(245, 158, 11, 0.3)',
            color: 'var(--status-amber)',
            padding: '4px 12px',
            borderRadius: 'var(--radius-pill)',
            fontSize: '0.75rem',
            display: 'flex',
            alignItems: 'center',
            gap: '6px'
          }}>
            <AlertCircle size={14} />
            Slow Window Detected: 2:00 PM – 5:00 PM (Flash perk recommended)
          </div>
        </div>

        {/* Visual Bar Chart */}
        <div style={{ display: 'flex', alignItems: 'flex-end', gap: '14px', height: '220px', paddingBottom: '30px', borderBottom: '1px solid rgba(255, 255, 255, 0.08)', position: 'relative' }}>
          {hourlyData.map((d, i) => {
            const hArrivals = (d.arrivals / maxVal) * 160;
            const hHandshakes = (d.handshakes / maxVal) * 160;
            const hCompleted = (d.completed / maxVal) * 160;
            const isSlow = d.hour >= '14:00' && d.hour <= '16:00';

            return (
              <div key={i} style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', height: '100%', justifyContent: 'flex-end', position: 'relative' }}>
                {isSlow && (
                  <div style={{ position: 'absolute', top: 0, fontSize: '0.65rem', color: 'var(--status-amber)', fontWeight: 600 }}>
                    Slow
                  </div>
                )}
                <div style={{ display: 'flex', alignItems: 'flex-end', gap: '3px', width: '100%', justifyContent: 'center' }}>
                  <div
                    title={`Arrivals: ${d.arrivals}`}
                    style={{
                      width: '8px',
                      height: `${hArrivals}px`,
                      background: 'rgba(6, 182, 212, 0.75)',
                      borderRadius: '3px 3px 0 0',
                      transition: 'height 0.3s ease'
                    }}
                  />
                  <div
                    title={`Handshakes: ${d.handshakes}`}
                    style={{
                      width: '8px',
                      height: `${hHandshakes}px`,
                      background: 'var(--brand-pink)',
                      borderRadius: '3px 3px 0 0',
                      transition: 'height 0.3s ease'
                    }}
                  />
                  <div
                    title={`Completed: ${d.completed}`}
                    style={{
                      width: '8px',
                      height: `${hCompleted}px`,
                      background: 'var(--brand-purple)',
                      borderRadius: '3px 3px 0 0',
                      transition: 'height 0.3s ease'
                    }}
                  />
                </div>
                <span style={{ position: 'absolute', bottom: '-24px', fontSize: '0.75rem', color: 'var(--text-muted)', fontFamily: 'var(--font-mono)' }}>
                  {d.hour}
                </span>
              </div>
            );
          })}
        </div>
      </div>

      {/* Privacy-Preserving Session Log */}
      <div className="glass-panel" style={{ padding: '24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
          <div>
            <h3 style={{ fontSize: '1.05rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '8px' }}>
              <ShieldCheck size={18} style={{ color: 'var(--status-emerald)' }} />
              Privacy-Preserving Audit Feed
            </h3>
            <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
              Zero Personal Identity Exposure: Merchant sees session hash, physical handshake method, and buffer progress. Names, photos, and match outcomes are strictly non-disclosed.
            </p>
          </div>
          <span className="badge badge-emerald">Encrypted & Anonymized</span>
        </div>

        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
            <thead>
              <tr style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.1)', textAlign: 'left', color: 'var(--text-muted)' }}>
                <th style={{ padding: '10px 12px' }}>Session Hash</th>
                <th style={{ padding: '10px 12px' }}>Timestamp</th>
                <th style={{ padding: '10px 12px' }}>Verification Vector</th>
                <th style={{ padding: '10px 12px' }}>Handshake RSSI</th>
                <th style={{ padding: '10px 12px' }}>Buffer Duration</th>
                <th style={{ padding: '10px 12px' }}>Status</th>
              </tr>
            </thead>
            <tbody>
              {recentSessions.map((s, idx) => (
                <tr key={idx} style={{ borderBottom: '1px solid rgba(255, 255, 255, 0.04)' }}>
                  <td style={{ padding: '12px', fontFamily: 'var(--font-mono)', color: '#C084FC' }}>{s.id}</td>
                  <td style={{ padding: '12px', color: 'var(--text-secondary)' }}>{s.time}</td>
                  <td style={{ padding: '12px' }}>
                    <span className={`badge ${s.vector === 'P2P_BLE' ? 'badge-cyan' : 'badge-amber'}`}>
                      {s.vector}
                    </span>
                  </td>
                  <td style={{ padding: '12px', fontFamily: 'var(--font-mono)' }}>{s.rssi}</td>
                  <td style={{ padding: '12px', color: 'var(--text-secondary)' }}>{s.duration}</td>
                  <td style={{ padding: '12px' }}>
                    <span className={`badge ${s.status === 'COMPLETED_BUFFER' ? 'badge-emerald' : 'badge-purple'}`}>
                      {s.status === 'COMPLETED_BUFFER' ? 'Concluded' : 'In Lockout'}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
