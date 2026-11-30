'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

export default function UsersPage() {
  const { data, searchQuery, mutate } = useAdmin();
  const [selectedId, setSelectedId] = useState<string>('u-neha');

  if (!data) {
    return (
      <AdminShell eyebrow="PEOPLE" title="Users">
        <div className="card">Loading users…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const users = data.users.filter(
    (u) =>
      !q ||
      u.name.toLowerCase().includes(q) ||
      u.status.toLowerCase().includes(q) ||
      u.gender.toLowerCase().includes(q)
  );
  const selected = users.find((u) => u.id === selectedId) ?? users[0] ?? null;

  return (
    <AdminShell eyebrow="PEOPLE" title="Users">
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: '1fr 350px',
          gap: 18,
          alignItems: 'start',
        }}
      >
        <div className="table-card">
          <table className="data-table">
            <thead>
              <tr>
                <th>Name</th>
                <th>Gender · age</th>
                <th>Verified</th>
                <th>Meetups</th>
                <th>No-shows</th>
                <th>Strikes</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {users.map((u) => {
                const isSelected = selected?.id === u.id;
                const badgeClass =
                  u.status === 'Active'
                    ? 'chip-green'
                    : u.status === 'Paused'
                      ? 'chip-pink'
                      : 'chip-amber';
                return (
                  <tr
                    key={u.id}
                    onClick={() => setSelectedId(u.id)}
                    className={isSelected ? 'selected-row' : ''}
                    style={{ cursor: 'pointer' }}
                  >
                    <td>
                      <strong>{u.name}</strong>
                    </td>
                    <td>
                      {u.gender} · {u.age}
                    </td>
                    <td>
                      {u.verified === 'Yes' ? (
                        <span className="chip chip-green">✓ Selfie verified</span>
                      ) : (
                        <span className="chip chip-grey">Pending</span>
                      )}
                    </td>
                    <td>{u.meetups}</td>
                    <td>{u.noShows}</td>
                    <td>{u.strikes}</td>
                    <td>
                      <span className={`chip ${badgeClass}`}>{u.status}</span>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>

        {selected && (
          <div className="card" style={{ padding: 20 }}>
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: 12,
                marginBottom: 16,
              }}
            >
              <div
                style={{
                  width: 44,
                  height: 44,
                  borderRadius: '50%',
                  background: '#1c092c',
                  color: '#ffffff',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontWeight: 700,
                  fontSize: 16,
                }}
              >
                {selected.initial}
              </div>
              <div>
                <strong style={{ fontSize: 16 }}>{selected.name}</strong>
                <div style={{ fontSize: 12.5, color: 'var(--muted)' }}>
                  {selected.gender} · {selected.age} · joined {selected.joined}
                </div>
              </div>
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
                [selected.meetups, 'Meetups'],
                [selected.noShows, 'No-shows'],
                [selected.strikes, 'Strikes'],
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
                  <div style={{ fontSize: 20, fontWeight: 700 }}>{val}</div>
                  <div style={{ fontSize: 11.5, color: 'var(--muted)' }}>
                    {label}
                  </div>
                </div>
              ))}
            </div>

            <div className="stat-label" style={{ marginBottom: 6 }}>
              HISTORY
            </div>
            <ul
              style={{
                margin: '0 0 14px',
                paddingLeft: 18,
                fontSize: 13,
                lineHeight: 1.75,
                color: '#3e314b',
              }}
            >
              {selected.history.map((h) => (
                <li key={h}>{h}</li>
              ))}
            </ul>

            <div
              style={{
                background: 'var(--surface-soft)',
                borderRadius: 10,
                padding: '10px 12px',
                fontSize: 12,
                color: 'var(--muted)',
                marginBottom: 14,
                lineHeight: 1.5,
              }}
            >
              Phone number is hidden here too. Contact users only through in-app support messages.
            </div>

            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/users/${selected.id}`,
                    { action: 'remove_strike' },
                    `Removed 1 strike from ${selected.name}`
                  )
                }
              >
                Remove a strike
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/users/${selected.id}`,
                    { action: 'reset_verification' },
                    `Reset verification for ${selected.name}`
                  )
                }
              >
                Reset verification
              </button>
              <button
                type="button"
                className="btn-pink"
                onClick={() =>
                  mutate(
                    `/api/admin/users/${selected.id}`,
                    { action: 'pause_30d' },
                    `Paused ${selected.name} for 30 days`
                  )
                }
              >
                Pause 30 days
              </button>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
