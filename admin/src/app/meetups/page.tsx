'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

type MeetupTab = 'upcoming' | 'live' | 'at_risk' | 'past' | 'all';

export default function MeetupsPage() {
  const { data, searchQuery, mutate } = useAdmin();
  const [tab, setTab] = useState<MeetupTab>('upcoming');

  if (!data) {
    return (
      <AdminShell eyebrow="OPERATIONS" title="Meetups">
        <div className="card">Loading meetups…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const rows = data.meetups.filter((m) => {
    if (tab === 'upcoming' && !['upcoming', 'at_risk'].includes(m.bucket)) {
      return false;
    }
    if (tab === 'live' && m.bucket !== 'live') return false;
    if (tab === 'at_risk' && m.bucket !== 'at_risk') return false;
    if (tab === 'past' && m.bucket !== 'past') return false;
    if (
      q &&
      !m.meetupLabel.toLowerCase().includes(q) &&
      !m.spot.toLowerCase().includes(q) &&
      !m.host.toLowerCase().includes(q)
    ) {
      return false;
    }
    return true;
  });

  return (
    <AdminShell eyebrow="OPERATIONS" title="Meetups">
      <div className="pill-bar">
        {(
          [
            ['upcoming', 'Upcoming'],
            ['live', 'Live'],
            ['at_risk', 'At risk'],
            ['past', 'Past'],
            ['all', 'All'],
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

      <div className="table-card">
        <table className="data-table">
          <thead>
            <tr>
              <th>When</th>
              <th>Meetup</th>
              <th>Spot</th>
              <th>Men</th>
              <th>Women</th>
              <th>Status</th>
              <th>Host</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={8} style={{ color: 'var(--muted)' }}>
                  No meetups in this view.
                </td>
              </tr>
            ) : (
              rows.map((m) => (
                <tr key={m.id}>
                  <td>{m.when}</td>
                  <td>
                    <strong>{m.meetupLabel}</strong>{' '}
                    <span style={{ color: 'var(--muted)' }}>{m.sizeTag}</span>
                  </td>
                  <td>{m.spot}</td>
                  <td style={{ color: 'var(--purple-bar)', fontWeight: 600 }}>
                    {m.men}
                  </td>
                  <td style={{ color: 'var(--orange-bar)', fontWeight: 600 }}>
                    {m.women}
                  </td>
                  <td>
                    <span
                      className={`chip ${
                        m.status === 'Full'
                          ? 'chip-purple'
                          : m.status === 'Cut-off in 3 h'
                            ? 'chip-amber'
                            : m.status === 'Cancelled'
                              ? 'chip-pink'
                              : 'chip-grey'
                      }`}
                    >
                      {m.status}
                    </span>
                  </td>
                  <td>{m.host}</td>
                  <td style={{ textAlign: 'right' }}>
                    {m.status !== 'Cancelled' && m.status !== 'Done' && (
                      <button
                        type="button"
                        className="btn-outline"
                        onClick={() =>
                          mutate(
                            `/api/admin/meetups/${m.id}/cancel`,
                            {},
                            `Cancelled ${m.meetupLabel} (${m.when}) and refunded deposits`
                          )
                        }
                      >
                        Force-cancel + refund
                      </button>
                    )}
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      <div style={{ fontSize: 12, color: 'var(--muted)', marginTop: 10 }}>
        Force-cancel refunds every deposit and adds no strikes. The reason is sent to everyone in the meetup.
      </div>
    </AdminShell>
  );
}
