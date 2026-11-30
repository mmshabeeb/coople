'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

type RulesTab = 'vibes' | 'interests' | 'presets' | 'settings';

export default function VibesPage() {
  const { data, searchQuery, mutate } = useAdmin();
  const [tab, setTab] = useState<RulesTab>('vibes');

  if (!data) {
    return (
      <AdminShell eyebrow="RULES THE APP READS" title="Vibes, interests & settings">
        <div className="card">Loading rules…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const vibes = data.vibes.filter(
    (v) =>
      !q ||
      v.name.toLowerCase().includes(q) ||
      v.venueTypes.toLowerCase().includes(q)
  );
  const interests = (data.interests ?? []).filter(
    (i) =>
      !q ||
      i.name.toLowerCase().includes(q) ||
      i.category.toLowerCase().includes(q)
  );

  return (
    <AdminShell eyebrow="RULES THE APP READS" title="Vibes, interests & settings">
      <div className="pill-bar">
        {(
          [
            ['vibes', `Vibes (${vibes.length})`],
            ['interests', `Interests (${interests.length})`],
            ['presets', 'Preset messages'],
            ['settings', 'App settings'],
          ] as const
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            className={`pill-btn ${tab === k ? 'active' : ''}`}
            onClick={() => setTab(k)}
          >
            {label}
          </button>
        ))}
      </div>

      {tab === 'vibes' && (
        <>
          <div className="table-card">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Vibe</th>
                  <th>Venue types</th>
                  <th>Sizes</th>
                  <th>Time window</th>
                  <th>Meetups / week</th>
                  <th>On</th>
                </tr>
              </thead>
              <tbody>
                {vibes.map((v) => (
                  <tr key={v.id}>
                    <td>
                      <span
                        style={{
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: 10,
                          fontWeight: 600,
                        }}
                      >
                        <span
                          style={{
                            width: 11,
                            height: 11,
                            borderRadius: 3,
                            background: v.color,
                            display: 'inline-block',
                          }}
                        />
                        {v.name}
                      </span>
                    </td>
                    <td>{v.venueTypes}</td>
                    <td>{v.sizes}</td>
                    <td>{v.timeWindow}</td>
                    <td>{v.meetupsPerWeek}</td>
                    <td>
                      <button
                        type="button"
                        role="switch"
                        aria-checked={v.active}
                        aria-label={`Toggle ${v.name}`}
                        className={`switch ${v.active ? 'on' : 'off'}`}
                        onClick={() =>
                          mutate(
                            `/api/admin/vibes/${v.id}`,
                            {},
                            `${v.name} turned ${v.active ? 'off' : 'on'}`
                          )
                        }
                      >
                        <span className="switch-knob" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <div style={{ fontSize: 12, color: 'var(--muted)', marginTop: 10 }}>
            Sizes above 5+5 are blocked at launch by the group cap setting.
          </div>
        </>
      )}

      {tab === 'interests' && (
        <div className="table-card">
          <table className="data-table">
            <thead>
              <tr>
                <th>Interest</th>
                <th>Category</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {interests.map((item) => (
                <tr key={item.id}>
                  <td style={{ fontWeight: 600 }}>{item.name}</td>
                  <td style={{ textTransform: 'capitalize' }}>{item.category}</td>
                  <td>{item.active ? 'Active' : 'Off'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === 'presets' && (
        <div className="table-card">
          <table className="data-table">
            <thead>
              <tr>
                <th>Code</th>
                <th>Preset text</th>
                <th>Sender role</th>
                <th>Geofence requirement</th>
              </tr>
            </thead>
            <tbody>
              {data.presets.map((p) => (
                <tr key={p.code}>
                  <td>
                    <code>{p.code}</code>
                  </td>
                  <td>
                    <strong>{p.text}</strong>
                  </td>
                  <td>{p.senderRole}</td>
                  <td>
                    <span
                      className={`chip ${p.needsZone ? 'chip-amber' : 'chip-grey'}`}
                    >
                      {p.needsZone ? 'Inside 150 m zone' : 'Anywhere'}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === 'settings' && (
        <div className="table-card">
          <table className="data-table">
            <thead>
              <tr>
                <th>Setting key</th>
                <th>Value</th>
                <th>Description</th>
                <th />
              </tr>
            </thead>
            <tbody>
              {data.settings.map((s) => (
                <tr key={s.key}>
                  <td>
                    <code>{s.key}</code>
                  </td>
                  <td>
                    <strong>{s.valueInt}</strong>
                  </td>
                  <td style={{ color: 'var(--muted)' }}>{s.description}</td>
                  <td style={{ textAlign: 'right' }}>
                    <div style={{ display: 'inline-flex', gap: 6 }}>
                      <button
                        type="button"
                        className="btn-outline"
                        onClick={() =>
                          mutate(
                            '/api/admin/settings',
                            { key: s.key, valueInt: Math.max(1, s.valueInt - 1) },
                            `Updated ${s.key} to ${Math.max(1, s.valueInt - 1)}`
                          )
                        }
                      >
                        -
                      </button>
                      <button
                        type="button"
                        className="btn-outline"
                        onClick={() =>
                          mutate(
                            '/api/admin/settings',
                            { key: s.key, valueInt: s.valueInt + 1 },
                            `Updated ${s.key} to ${s.valueInt + 1}`
                          )
                        }
                      >
                        +
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </AdminShell>
  );
}
