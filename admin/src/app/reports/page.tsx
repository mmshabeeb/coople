'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

type ReportFilter = 'open' | 'urgent' | 'closed' | 'all';

export default function ReportsPage() {
  const { data, searchQuery, mutate } = useAdmin();
  const [filter, setFilter] = useState<ReportFilter>('open');
  const [selectedId, setSelectedId] = useState<string>('rep-1');

  if (!data) {
    return (
      <AdminShell eyebrow="SAFETY" title="Reports queue">
        <div className="card">Loading safety reports…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const filtered = data.reports.filter((r) => {
    if (filter === 'open' && r.status !== 'Open') return false;
    if (filter === 'urgent' && !(r.status === 'Open' && r.urgent)) return false;
    if (filter === 'closed' && r.status !== 'Closed') return false;
    if (
      q &&
      !r.title.toLowerCase().includes(q) &&
      !r.reportedPerson.name.toLowerCase().includes(q) &&
      !r.meetupLine.toLowerCase().includes(q)
    ) {
      return false;
    }
    return true;
  });

  const selected =
    filtered.find((r) => r.id === selectedId) ?? filtered[0] ?? null;
  const openCount = data.reports.filter((r) => r.status === 'Open').length;
  const urgentCount = data.reports.filter(
    (r) => r.status === 'Open' && r.urgent
  ).length;

  return (
    <AdminShell eyebrow="SAFETY" title="Reports queue">
      <div className="pill-bar">
        {(
          [
            ['open', `Open (${openCount})`],
            ['urgent', `Urgent (${urgentCount})`],
            ['closed', 'Closed'],
            ['all', 'All'],
          ] as const
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            className={`pill-btn ${filter === k ? 'active' : ''}`}
            onClick={() => setFilter(k)}
          >
            {label}
          </button>
        ))}
      </div>

      <div
        style={{
          display: 'grid',
          gridTemplateColumns: '380px 1fr',
          gap: 16,
          alignItems: 'start',
        }}
      >
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {filtered.length === 0 ? (
            <div className="card" style={{ color: 'var(--muted)' }}>
              No reports in this view.
            </div>
          ) : (
            filtered.map((rep) => {
              const isSelected = selected?.id === rep.id;
              return (
                <button
                  key={rep.id}
                  type="button"
                  onClick={() => setSelectedId(rep.id)}
                  className="card"
                  style={{
                    textAlign: 'left',
                    cursor: 'pointer',
                    background: isSelected ? '#fdf2f6' : 'var(--surface)',
                    borderColor: isSelected
                      ? 'var(--danger-border)'
                      : 'var(--border)',
                  }}
                >
                  <div
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      marginBottom: 8,
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                      <span
                        className={`chip ${rep.urgent ? 'chip-pink' : 'chip-grey'}`}
                      >
                        {rep.urgent ? 'Urgent' : 'Normal'}
                      </span>
                      <span style={{ fontSize: 12, color: 'var(--muted)' }}>
                        {rep.ago}
                      </span>
                    </div>
                    <span
                      style={{
                        fontSize: 12,
                        fontWeight: 600,
                        color:
                          rep.status === 'Open'
                            ? 'var(--pink-dark)'
                            : 'var(--muted)',
                      }}
                    >
                      {rep.status}
                    </span>
                  </div>
                  <div style={{ fontWeight: 600, fontSize: 14, marginBottom: 4 }}>
                    {rep.title}
                  </div>
                  <div style={{ fontSize: 12, color: 'var(--muted)' }}>
                    {rep.meetupLine}
                  </div>
                </button>
              );
            })
          )}
        </div>

        {selected && (
          <div className="card" style={{ padding: 22 }}>
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'flex-start',
                marginBottom: 16,
              }}
            >
              <div>
                <span
                  className={`chip ${selected.urgent ? 'chip-pink' : 'chip-grey'}`}
                >
                  {selected.urgent ? 'Urgent' : 'Normal'}
                </span>
                <h2 style={{ margin: '10px 0 4px', fontSize: 20 }}>
                  {selected.title}
                </h2>
                <div style={{ fontSize: 12.5, color: 'var(--muted)' }}>
                  {selected.meetupLine} · {selected.reportedAtText}
                </div>
              </div>
              <span
                style={{
                  fontSize: 12,
                  fontWeight: 700,
                  color: 'var(--muted)',
                  letterSpacing: '0.04em',
                }}
              >
                {selected.status.toUpperCase()}
              </span>
            </div>

            <div className="grid-2" style={{ marginBottom: 18 }}>
              <div
                style={{
                  background: 'var(--surface-soft)',
                  borderRadius: 12,
                  padding: 14,
                }}
              >
                <div className="stat-label" style={{ marginBottom: 6 }}>
                  REPORTED PERSON
                </div>
                <div style={{ fontWeight: 700, fontSize: 15 }}>
                  {selected.reportedPerson.name} · {selected.reportedPerson.age}
                </div>
                <div style={{ fontSize: 12.5, color: 'var(--muted)', marginTop: 4 }}>
                  {selected.reportedPerson.meta}
                </div>
              </div>

              <div
                style={{
                  background: 'var(--surface-soft)',
                  borderRadius: 12,
                  padding: 14,
                }}
              >
                <div className="stat-label" style={{ marginBottom: 6 }}>
                  REPORTED BY
                </div>
                <div style={{ fontWeight: 700, fontSize: 15 }}>
                  {selected.reportedBy.name} · {selected.reportedBy.age}
                </div>
                <div style={{ fontSize: 12.5, color: 'var(--muted)', marginTop: 4 }}>
                  Identity never shown to the reported person
                </div>
              </div>
            </div>

            <div style={{ marginBottom: 18 }}>
              <div className="stat-label" style={{ marginBottom: 6 }}>
                WHAT THEY WROTE
              </div>
              <div style={{ fontSize: 14, lineHeight: 1.55 }}>
                {selected.whatTheyWrote}
              </div>
            </div>

            <div style={{ marginBottom: 18 }}>
              <div className="stat-label" style={{ marginBottom: 8 }}>
                MEETUP TIMELINE
              </div>
              <ol
                style={{
                  margin: 0,
                  paddingLeft: 18,
                  fontSize: 13.5,
                  color: '#3e314b',
                  lineHeight: 1.75,
                }}
              >
                {selected.timeline.map((step) => (
                  <li key={step}>{step}</li>
                ))}
              </ol>
            </div>

            <div
              style={{
                background: '#fdf3dc',
                border: '1px solid #f5dfa8',
                borderRadius: 10,
                padding: '10px 14px',
                fontSize: 12.5,
                color: '#7a5204',
                marginBottom: 16,
              }}
            >
              Rule: a second independent safety report pauses the account automatically.
            </div>

            <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
              <button
                type="button"
                className="btn-pink"
                onClick={() =>
                  mutate(
                    `/api/admin/reports/${selected.id}`,
                    { action: 'pause' },
                    `${selected.reportedPerson.name} paused and report closed`
                  )
                }
              >
                Pause account
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/reports/${selected.id}`,
                    { action: 'warn' },
                    `Warning + 1 strike recorded for ${selected.reportedPerson.name}`
                  )
                }
              >
                Warn + 1 strike
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/reports/${selected.id}`,
                    { action: 'no_action' },
                    'Report closed with no action'
                  )
                }
              >
                No action
              </button>
              <button
                type="button"
                className="btn-outline"
                onClick={() =>
                  mutate(
                    `/api/admin/reports/${selected.id}`,
                    { action: 'call' },
                    `Support callback queued for ${selected.reportedBy.name}`
                  )
                }
              >
                Call reporter
              </button>
            </div>

            <div style={{ fontSize: 12, color: 'var(--muted)', marginTop: 12 }}>
              Every action is logged with your name. Voice from Tap &amp; Talk is never recorded, so there is no audio to review.
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
