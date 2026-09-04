import React, { useState } from 'react';
import { Clock, ShieldAlert, Plus, Trash2, Check, Save, AlertCircle, Calendar } from 'lucide-react';

export default function OperatingHoursAndBlackout() {
  const [maxPairs, setMaxPairs] = useState(10);
  const [saveSuccess, setSaveSuccess] = useState(false);

  // Weekly hours schedule
  const [hours, setHours] = useState({
    mon: { open: '08:30', close: '22:30', enabled: true },
    tue: { open: '08:30', close: '22:30', enabled: true },
    wed: { open: '08:30', close: '22:30', enabled: true },
    thu: { open: '08:30', close: '23:00', enabled: true },
    fri: { open: '08:30', close: '23:30', enabled: true },
    sat: { open: '09:00', close: '23:30', enabled: true },
    sun: { open: '09:00', close: '22:30', enabled: true }
  });

  // Blackout windows (e.g. peak dinner rushes where Coople tables shouldn't be reserved)
  const [blackouts, setBlackouts] = useState([
    { id: 1, day: 'Friday', from: '19:30', to: '21:30', reason: 'Peak Friday Dinner Rush' },
    { id: 2, day: 'Saturday', from: '20:00', to: '22:00', reason: 'Saturday Night Live Music Rush' }
  ]);

  const [newDay, setNewDay] = useState('Sunday');
  const [newFrom, setNewFrom] = useState('13:00');
  const [newTo, setNewTo] = useState('15:00');
  const [newReason, setNewReason] = useState('Sunday Brunch Peak');

  const addBlackout = () => {
    if (!newReason) return;
    setBlackouts(prev => [
      ...prev,
      { id: Date.now(), day: newDay, from: newFrom, to: newTo, reason: newReason }
    ]);
    setNewReason('');
  };

  const removeBlackout = (id) => {
    setBlackouts(prev => prev.filter(b => b.id !== id));
  };

  const handleSave = () => {
    setSaveSuccess(true);
    setTimeout(() => setSaveSuccess(false), 2500);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <h2 style={{ fontSize: '1.4rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '10px' }}>
            <Clock style={{ color: 'var(--brand-pink)' }} size={24} />
            Hours & Capacity Controls (Peak Blackout Windows)
          </h2>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>
            Define operating schedule and blackout peak dining rushes to protect your high-revenue dinner reservations.
          </p>
        </div>

        <button onClick={handleSave} className="btn-primary" style={{ fontSize: '0.85rem' }}>
          {saveSuccess ? <Check size={16} /> : <Save size={16} />}
          {saveSuccess ? "Configuration Saved!" : "Save Operational Rules"}
        </button>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(350px, 1.2fr) minmax(320px, 1fr)', gap: '24px' }}>
        
        {/* Left Column: Weekly Schedule & Max Capacity */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
          
          {/* Capacity Control */}
          <div className="glass-panel" style={{ padding: '24px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
              <div>
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700 }}>Maximum Concurrent Coople Party Limit</h3>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                  Number of active paired tables allowed inside the venue at any given time.
                </p>
              </div>
              <span className="badge badge-purple" style={{ fontSize: '0.9rem', padding: '4px 12px' }}>
                {maxPairs} Pairs ({maxPairs * 2} Guests)
              </span>
            </div>

            <input
              type="range"
              min="3"
              max="25"
              value={maxPairs}
              onChange={(e) => setMaxPairs(parseInt(e.target.value))}
            />
            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '6px' }}>
              <span>Intimate (3 pairs)</span>
              <span>Moderate (10 pairs)</span>
              <span>Large Hall (25 pairs)</span>
            </div>
          </div>

          {/* Weekly Hours Table */}
          <div className="glass-panel" style={{ padding: '24px' }}>
            <h3 style={{ fontSize: '1.05rem', fontWeight: 700, marginBottom: '16px', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Calendar size={18} style={{ color: 'var(--brand-purple)' }} />
              Weekly Operating Windows
            </h3>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              {Object.entries(hours).map(([dayKey, val]) => (
                <div key={dayKey} style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-sm)',
                  background: 'rgba(255, 255, 255, 0.03)',
                  border: '1px solid rgba(255, 255, 255, 0.06)'
                }}>
                  <span style={{ fontWeight: 600, textTransform: 'capitalize', width: '80px', color: 'var(--text-primary)' }}>
                    {dayKey}
                  </span>

                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '0.85rem' }}>
                    <input
                      type="time"
                      value={val.open}
                      onChange={(e) => setHours(prev => ({ ...prev, [dayKey]: { ...prev[dayKey], open: e.target.value } }))}
                      style={{ background: 'rgba(0, 0, 0, 0.4)', border: '1px solid rgba(255, 255, 255, 0.1)', color: '#fff', borderRadius: '4px', padding: '4px 8px', outline: 'none' }}
                    />
                    <span style={{ color: 'var(--text-dim)' }}>to</span>
                    <input
                      type="time"
                      value={val.close}
                      onChange={(e) => setHours(prev => ({ ...prev, [dayKey]: { ...prev[dayKey], close: e.target.value } }))}
                      style={{ background: 'rgba(0, 0, 0, 0.4)', border: '1px solid rgba(255, 255, 255, 0.1)', color: '#fff', borderRadius: '4px', padding: '4px 8px', outline: 'none' }}
                    />
                  </div>
                </div>
              ))}
            </div>
          </div>

        </div>

        {/* Right Column: Peak Blackout Windows */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
          
          <div className="glass-panel" style={{ padding: '24px', display: 'flex', flexDirection: 'column', gap: '18px' }}>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <ShieldAlert size={20} style={{ color: 'var(--status-amber)' }} />
                <h3 style={{ fontSize: '1.05rem', fontWeight: 700 }}>Peak Blackout Protection Windows</h3>
              </div>
              <p style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: '4px' }}>
                Coople handshakes and arrival notifications are automatically paused during these hours to ensure floor tables remain reserved for walk-ins and full dinners.
              </p>
            </div>

            {/* List of active blackouts */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              {blackouts.map(b => (
                <div key={b.id} style={{
                  background: 'rgba(245, 158, 11, 0.08)',
                  border: '1px solid rgba(245, 158, 11, 0.25)',
                  borderRadius: 'var(--radius-md)',
                  padding: '12px 14px',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center'
                }}>
                  <div>
                    <div style={{ fontWeight: 700, fontSize: '0.85rem', color: 'var(--status-amber)' }}>
                      {b.day} • {b.from} to {b.to}
                    </div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '2px' }}>
                      {b.reason}
                    </div>
                  </div>
                  <button
                    onClick={() => removeBlackout(b.id)}
                    className="btn-ghost"
                    style={{ color: '#FDA4AF', padding: '6px' }}
                    title="Remove Blackout Window"
                  >
                    <Trash2 size={15} />
                  </button>
                </div>
              ))}
            </div>

            {/* Add New Blackout Window */}
            <div style={{
              background: 'rgba(255, 255, 255, 0.03)',
              borderRadius: 'var(--radius-md)',
              padding: '16px',
              border: '1px solid rgba(255, 255, 255, 0.08)',
              display: 'flex',
              flexDirection: 'column',
              gap: '12px'
            }}>
              <div style={{ fontWeight: 600, fontSize: '0.85rem' }}>Schedule Blackout Window</div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '8px' }}>
                <div>
                  <label style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Day</label>
                  <select
                    value={newDay}
                    onChange={(e) => setNewDay(e.target.value)}
                    style={{ width: '100%', background: 'rgba(0,0,0,0.5)', border: '1px solid rgba(255,255,255,0.1)', color: '#fff', borderRadius: '4px', padding: '6px', fontSize: '0.8rem' }}
                  >
                    {['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].map(d => (
                      <option key={d} value={d}>{d}</option>
                    ))}
                  </select>
                </div>

                <div>
                  <label style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Start Time</label>
                  <input
                    type="time"
                    value={newFrom}
                    onChange={(e) => setNewFrom(e.target.value)}
                    style={{ width: '100%', background: 'rgba(0,0,0,0.5)', border: '1px solid rgba(255,255,255,0.1)', color: '#fff', borderRadius: '4px', padding: '6px', fontSize: '0.8rem' }}
                  />
                </div>

                <div>
                  <label style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>End Time</label>
                  <input
                    type="time"
                    value={newTo}
                    onChange={(e) => setNewTo(e.target.value)}
                    style={{ width: '100%', background: 'rgba(0,0,0,0.5)', border: '1px solid rgba(255,255,255,0.1)', color: '#fff', borderRadius: '4px', padding: '6px', fontSize: '0.8rem' }}
                  />
                </div>
              </div>

              <div>
                <label style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Label / Peak Reason</label>
                <input
                  type="text"
                  placeholder="e.g. Saturday Evening Live Jazz"
                  value={newReason}
                  onChange={(e) => setNewReason(e.target.value)}
                  style={{ width: '100%', background: 'rgba(0,0,0,0.5)', border: '1px solid rgba(255,255,255,0.1)', color: '#fff', borderRadius: '4px', padding: '8px', fontSize: '0.8rem' }}
                />
              </div>

              <button
                type="button"
                onClick={addBlackout}
                className="btn-secondary"
                style={{ fontSize: '0.8rem', padding: '8px 14px', justifyContent: 'center' }}
              >
                <Plus size={14} />
                Add Blackout Window
              </button>
            </div>

          </div>

        </div>

      </div>
    </div>
  );
}
