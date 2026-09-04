import React, { useState } from 'react';
import { Tag, Send, Clock, Radio, Gift, Check, Sparkles, AlertCircle } from 'lucide-react';

export default function PerksAndOffers() {
  const [perkTitle, setPerkTitle] = useState('15% Flat Off on Artisanal Brews & Pastries');
  const [selectedWindow, setSelectedWindow] = useState('2pm_5pm');
  const [radiusKm, setRadiusKm] = useState(4.0);
  const [isBroadcasting, setIsBroadcasting] = useState(false);
  const [broadcastDone, setBroadcastDone] = useState(false);
  const [estimatedAudience, setEstimatedAudience] = useState(42);

  const handleBroadcast = () => {
    setIsBroadcasting(true);
    setTimeout(() => {
      setIsBroadcasting(false);
      setBroadcastDone(true);
      setTimeout(() => setBroadcastDone(false), 3500);
    }, 1200);
  };

  const handleRadiusChange = (val) => {
    setRadiusKm(val);
    // Dynamic audience estimate based on radius
    setEstimatedAudience(Math.round(val * val * 2.6));
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Header */}
      <div>
        <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
          <Tag style={{ color: 'var(--brand-pink)' }} size={24} />
          Dynamic Perk & Off-Peak Traffic Booster
        </h2>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
          Incentivize real-world check-ins during slow hours. Auto-broadcast flash incentives to active app users in your vicinity.
        </p>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(350px, 1.3fr) minmax(300px, 1fr)', gap: '24px' }}>
        
        {/* Left: Configuration Form */}
        <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
          <div>
            <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: 'var(--text-secondary)', marginBottom: '8px' }}>
              Coople-Exclusive Perk Offer Text
            </label>
            <input
              type="text"
              value={perkTitle}
              onChange={(e) => setPerkTitle(e.target.value)}
              style={{
                width: '100%',
                background: 'rgba(255, 255, 255, 0.05)',
                border: '1px solid rgba(255, 255, 255, 0.15)',
                borderRadius: 'var(--radius-md)',
                padding: '12px 16px',
                color: 'var(--text-primary)',
                fontFamily: 'var(--font-sans)',
                fontSize: '0.95rem',
                outline: 'none'
              }}
              placeholder="e.g. 15% flat off table bill"
            />
          </div>

          {/* Time Window Scheduler */}
          <div>
            <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, color: 'var(--text-secondary)', marginBottom: '8px' }}>
              Target Off-Peak Traffic Window
            </label>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <button
                type="button"
                onClick={() => setSelectedWindow('2pm_5pm')}
                style={{
                  padding: '12px',
                  borderRadius: 'var(--radius-md)',
                  border: selectedWindow === '2pm_5pm' ? '1px solid var(--brand-pink)' : '1px solid rgba(255, 255, 255, 0.1)',
                  background: selectedWindow === '2pm_5pm' ? 'rgba(255, 90, 121, 0.12)' : 'rgba(255, 255, 255, 0.03)',
                  color: selectedWindow === '2pm_5pm' ? '#FFFFFF' : 'var(--text-secondary)',
                  cursor: 'pointer',
                  textAlign: 'left',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '4px'
                }}
              >
                <span style={{ fontWeight: 700, fontSize: '0.9rem', color: selectedWindow === '2pm_5pm' ? 'var(--brand-pink)' : 'inherit' }}>
                  2:00 PM – 5:00 PM (Off-Peak)
                </span>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Average occupancy: 22%</span>
              </button>

              <button
                type="button"
                onClick={() => setSelectedWindow('8pm_10pm')}
                style={{
                  padding: '12px',
                  borderRadius: 'var(--radius-md)',
                  border: selectedWindow === '8pm_10pm' ? '1px solid var(--brand-pink)' : '1px solid rgba(255, 255, 255, 0.1)',
                  background: selectedWindow === '8pm_10pm' ? 'rgba(255, 90, 121, 0.12)' : 'rgba(255, 255, 255, 0.03)',
                  color: selectedWindow === '8pm_10pm' ? '#FFFFFF' : 'var(--text-secondary)',
                  cursor: 'pointer',
                  textAlign: 'left',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '4px'
                }}
              >
                <span style={{ fontWeight: 700, fontSize: '0.9rem', color: selectedWindow === '8pm_10pm' ? 'var(--brand-pink)' : 'inherit' }}>
                  8:00 PM – 10:00 PM (Night Lounge)
                </span>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Average occupancy: 48%</span>
              </button>
            </div>
          </div>

          {/* Broadcast Radius Slider */}
          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '8px', fontSize: '0.85rem' }}>
              <span style={{ fontWeight: 600, color: 'var(--text-secondary)' }}>Broadcast Push Radius</span>
              <span style={{ fontWeight: 700, color: '#06B6D4' }}>{radiusKm.toFixed(1)} km</span>
            </div>
            <input
              type="range"
              min="1.0"
              max="6.0"
              step="0.5"
              value={radiusKm}
              onChange={(e) => handleRadiusChange(parseFloat(e.target.value))}
            />
            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
              <span>Walking (1.0 km)</span>
              <span>Neighborhood (3.5 km)</span>
              <span>Metro District (6.0 km)</span>
            </div>
          </div>

          {/* Action Button */}
          <button
            onClick={handleBroadcast}
            disabled={isBroadcasting}
            className="btn-primary"
            style={{ padding: '14px', fontSize: '0.95rem', width: '100%', marginTop: '6px' }}
          >
            {isBroadcasting ? (
              <>
                <Radio className="animate-spin" size={18} />
                Broadcasting Geo-Push...
              </>
            ) : broadcastDone ? (
              <>
                <Check size={18} />
                Perk Dispatched to {estimatedAudience} Active Users!
              </>
            ) : (
              <>
                <Send size={18} />
                Broadcast Flash Perk ({estimatedAudience} Matching Users)
              </>
            )}
          </button>
        </div>

        {/* Right: Live Preview Card (How Mobile Users See It) */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div className="glass-panel" style={{ padding: '24px', position: 'relative', overflow: 'hidden' }}>
            <div style={{
              position: 'absolute',
              top: '-30px',
              right: '-30px',
              width: '120px',
              height: '120px',
              borderRadius: '50%',
              background: 'radial-gradient(circle, rgba(255, 90, 121, 0.25) 0%, transparent 70%)',
              pointerEvents: 'none'
            }} />

            <span className="badge badge-purple" style={{ marginBottom: '12px' }}>
              <Gift size={12} />
              Mobile App User Card Preview
            </span>

            <h4 style={{ fontSize: '1.15rem', fontWeight: 700, color: 'var(--text-primary)', marginTop: '6px' }}>
              {perkTitle || "15% Flat Off on Table Bill"}
            </h4>
            <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', marginTop: '4px' }}>
              At The Roastery & Artisan Lab • Valid during your active session
            </p>

            <div style={{
              background: 'rgba(255, 255, 255, 0.04)',
              border: '1px dashed rgba(255, 90, 121, 0.4)',
              borderRadius: 'var(--radius-md)',
              padding: '14px',
              marginTop: '16px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between'
            }}>
              <div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Redemption Trigger</div>
                <div style={{ fontSize: '0.85rem', fontWeight: 600, color: 'var(--status-emerald)' }}>
                  Auto-Unlocks at `PROXIMITY_VERIFIED`
                </div>
              </div>
              <span className="badge badge-emerald">Verified In-Person</span>
            </div>

            <div style={{ marginTop: '16px', display: 'flex', alignItems: 'center', gap: '10px', fontSize: '0.8rem', color: 'var(--text-muted)' }}>
              <Sparkles size={14} style={{ color: 'var(--brand-pink)' }} />
              Targeting users with matching active availability windows.
            </div>
          </div>

          {/* Telemetry Summary */}
          <div className="glass-panel" style={{ padding: '18px', fontSize: '0.85rem' }}>
            <div style={{ fontWeight: 600, color: 'var(--text-primary)', marginBottom: '8px' }}>
              Active Flash Perk Performance
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-secondary)', padding: '6px 0' }}>
              <span>Total Dispatched Today:</span>
              <span style={{ fontWeight: 700, color: 'var(--text-primary)' }}>184 Push Alerts</span>
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-secondary)', padding: '6px 0' }}>
              <span>Table Arrivals Generated:</span>
              <span style={{ fontWeight: 700, color: 'var(--brand-pink)' }}>18 Check-ins (9.8%)</span>
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between', color: 'var(--text-secondary)', padding: '6px 0' }}>
              <span>Coupons Redeemed:</span>
              <span style={{ fontWeight: 700, color: 'var(--status-emerald)' }}>14 Completed Buffers</span>
            </div>
          </div>
        </div>

      </div>
    </div>
  );
}
