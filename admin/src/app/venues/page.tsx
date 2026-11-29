'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

export default function VenuesPage() {
  const { data, searchQuery, mutate } = useAdmin();
  const [selectedId, setSelectedId] = useState<number>(1);
  const [newSpot, setNewSpot] = useState('');
  const [addingSpot, setAddingSpot] = useState(false);

  if (!data) {
    return (
      <AdminShell eyebrow="PLACES" title="Venues & meeting spots">
        <div className="card">Loading Calicut venues…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const venues = data.venues.filter(
    (v) =>
      !q ||
      v.name.toLowerCase().includes(q) ||
      v.area.toLowerCase().includes(q)
  );
  const selected =
    venues.find((v) => v.id === selectedId) ?? venues[0] ?? data.venues[0];

  return (
    <AdminShell eyebrow="PLACES" title="Venues & meeting spots">
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: '1fr 440px',
          gap: 18,
          alignItems: 'start',
        }}
      >
        {/* Stylized Calicut interactive map */}
        <div
          className="card"
          style={{
            padding: 0,
            overflow: 'hidden',
            height: 450,
            position: 'relative',
            background: '#efeaf4',
          }}
        >
          {/* Arabian Sea band */}
          <div
            style={{
              position: 'absolute',
              left: 0,
              top: 0,
              bottom: 0,
              width: '18%',
              background: '#c9e4f5',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <span
              style={{
                writingMode: 'vertical-rl',
                transform: 'rotate(180deg)',
                fontSize: 13,
                color: '#5a7994',
                letterSpacing: '0.05em',
              }}
            >
              Arabian Sea
            </span>
          </div>

          {/* Road grid lines matching PDF screenshot */}
          {[33, 56, 77].map((x) => (
            <div
              key={`vx-${x}`}
              style={{
                position: 'absolute',
                left: `${x}%`,
                top: 0,
                bottom: 0,
                width: 9,
                background: '#ffffff',
              }}
            />
          ))}
          {[28, 56, 82].map((y) => (
            <div
              key={`hy-${y}`}
              style={{
                position: 'absolute',
                top: `${y}%`,
                left: '18%',
                right: 0,
                height: 9,
                background: '#ffffff',
              }}
            />
          ))}

          {/* Venue count pins */}
          {venues.map((v) => {
            const active = selected?.id === v.id;
            return (
              <button
                key={v.id}
                type="button"
                title={v.name}
                onClick={() => {
                  setSelectedId(v.id);
                  setAddingSpot(false);
                }}
                style={{
                  position: 'absolute',
                  left: `${v.pinX}%`,
                  top: `${v.pinY}%`,
                  transform: 'translate(-50%, -50%)',
                  minWidth: 38,
                  height: 30,
                  padding: '0 10px',
                  borderRadius: 999,
                  border: active
                    ? '2px solid #ffffff'
                    : '1px solid rgba(22,9,33,0.12)',
                  background: active
                    ? 'var(--pink)'
                    : v.id === 2
                      ? '#ffffff'
                      : '#1c092c',
                  color: active || v.id !== 2 ? '#ffffff' : 'var(--text)',
                  fontWeight: 700,
                  fontSize: 13,
                  cursor: 'pointer',
                  boxShadow: '0 4px 12px rgba(22, 9, 33, 0.16)',
                }}
              >
                {v.pinCount}
              </button>
            );
          })}
        </div>

        {/* Venue Inspector Card */}
        {selected && (
          <div className="card" style={{ padding: 20 }}>
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'flex-start',
                marginBottom: 16,
              }}
            >
              <div>
                <strong style={{ fontSize: 17 }}>{selected.name}</strong>
                <div style={{ fontSize: 12.5, color: 'var(--muted)', marginTop: 2 }}>
                  {selected.type} · {selected.area}
                </div>
              </div>
              <span className="chip chip-grey">
                {selected.isPartner ? 'Partner' : 'Public'}
              </span>
            </div>

            <div className="stat-label" style={{ marginBottom: 8 }}>
              APPROVED MEETING SPOTS
            </div>
            <div
              style={{
                display: 'flex',
                flexDirection: 'column',
                gap: 8,
                marginBottom: 10,
              }}
            >
              {selected.spots.map((sp) => (
                <div
                  key={sp.id}
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    gap: 10,
                    border: '1px solid var(--border)',
                    borderRadius: 10,
                    padding: '8px 10px',
                  }}
                >
                  <span
                    style={{
                      fontSize: 11,
                      color: 'var(--muted)',
                      background: '#ede7f3',
                      borderRadius: 6,
                      padding: '4px 8px',
                    }}
                  >
                    photo
                  </span>
                  <span style={{ flex: 1, fontSize: 13.5, fontWeight: 500 }}>
                    {sp.name}
                  </span>
                  <button
                    type="button"
                    className="btn-outline"
                    style={{ padding: '4px 10px', fontSize: 12 }}
                    onClick={() =>
                      mutate(
                        `/api/admin/venues/${selected.id}`,
                        { action: 'save' },
                        `Edited spot "${sp.name}"`
                      )
                    }
                  >
                    Edit
                  </button>
                </div>
              ))}
            </div>

            {addingSpot ? (
              <div style={{ display: 'flex', gap: 8, marginBottom: 14 }}>
                <input
                  value={newSpot}
                  onChange={(e) => setNewSpot(e.target.value)}
                  placeholder="Spot name (e.g. East gate)"
                  style={{
                    flex: 1,
                    border: '1px solid var(--border)',
                    borderRadius: 8,
                    padding: '7px 10px',
                    fontSize: 13,
                  }}
                />
                <button
                  type="button"
                  className="btn-pink"
                  onClick={async () => {
                    if (!newSpot.trim()) return;
                    await mutate(
                      `/api/admin/venues/${selected.id}`,
                      { action: 'add_spot', spotName: newSpot.trim() },
                      `Added spot "${newSpot.trim()}"`
                    );
                    setNewSpot('');
                    setAddingSpot(false);
                  }}
                >
                  Add
                </button>
              </div>
            ) : (
              <button
                type="button"
                className="btn-outline"
                style={{ marginBottom: 16 }}
                onClick={() => setAddingSpot(true)}
              >
                + Add meeting spot
              </button>
            )}

            <div className="stat-label" style={{ marginBottom: 4 }}>
              PARTNER OFFER (COUPON)
            </div>
            <div style={{ fontSize: 13.5, marginBottom: 14 }}>
              {selected.offerText ?? 'None: public place'}
            </div>

            <div className="stat-label" style={{ marginBottom: 8 }}>
              ALLOWED VIBES
            </div>
            <div
              style={{
                display: 'flex',
                gap: 6,
                flexWrap: 'wrap',
                marginBottom: 16,
              }}
            >
              {selected.allowedVibes.map((v) => (
                <span key={v} className="btn-outline" style={{ padding: '5px 12px', fontSize: 12.5 }}>
                  {v}
                </span>
              ))}
            </div>

            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(3, 1fr)',
                gap: 8,
                marginBottom: 16,
              }}
            >
              {[
                [selected.meetupsPerWeek, 'meetups / week'],
                [selected.followers, 'followers'],
                [selected.safetyReports, 'safety reports'],
              ].map(([val, label]) => (
                <div
                  key={String(label)}
                  style={{
                    background: 'var(--surface-soft)',
                    borderRadius: 10,
                    padding: '10px 8px',
                    textAlign: 'center',
                  }}
                >
                  <div style={{ fontSize: 18, fontWeight: 700 }}>{val}</div>
                  <div style={{ fontSize: 11.5, color: 'var(--muted)' }}>
                    {label}
                  </div>
                </div>
              ))}
            </div>

            <div style={{ display: 'flex', gap: 10 }}>
              <button
                type="button"
                className="btn-pink"
                onClick={() =>
                  mutate(
                    `/api/admin/venues/${selected.id}`,
                    { action: 'save' },
                    `Saved ${selected.name}`
                  )
                }
              >
                Save
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/venues/${selected.id}`,
                    { action: 'toggle_active' },
                    selected.active
                      ? `Turned off ${selected.name}`
                      : `Re-enabled ${selected.name}`
                  )
                }
              >
                {selected.active ? 'Turn off venue' : 'Turn on venue'}
              </button>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
