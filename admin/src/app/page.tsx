'use client';

import Link from 'next/link';
import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';
import type { PeriodKey } from '@/server/types';

export default function DashboardPage() {
  const { data, searchQuery } = useAdmin();
  const [period, setPeriod] = useState<PeriodKey>('week');

  if (!data) {
    return (
      <AdminShell eyebrow="CALICUT · THIS WEEK" title="Dashboard">
        <div className="card">Loading dashboard metrics…</div>
      </AdminShell>
    );
  }

  const d = data.dashboardByPeriod[period];
  const openReports = data.reports.filter((r) => r.status === 'Open');
  const pendingKyc = data.verifications.filter((v) => v.status === 'pending');
  const q = searchQuery.trim().toLowerCase();
  const filteredSpots = q
    ? data.spotsThisWeek.filter((s) => s.spot.toLowerCase().includes(q))
    : data.spotsThisWeek;

  const maxSignup = Math.max(
    1,
    ...d.signups.map((s) => Math.max(s.men, s.women))
  );

  return (
    <AdminShell eyebrow={d.kicker} title="Dashboard">
      <div className="pill-bar">
        {(
          [
            ['today', 'Today'],
            ['week', 'This week'],
            ['30d', 'Last 30 days'],
          ] as const
        ).map(([key, label]) => (
          <button
            key={key}
            type="button"
            className={`pill-btn ${period === key ? 'active' : ''}`}
            onClick={() => setPeriod(key)}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Row 1: 4 status alert cards */}
      <div className="grid-4">
        <Link href="/reports" className="card card-urgent">
          <div className="stat-label" style={{ color: 'var(--pink-dark)' }}>
            URGENT REPORTS
          </div>
          <div className="stat-value">
            {openReports.filter((r) => r.urgent).length}
          </div>
          <div className="stat-sub">{d.oldestUrgentNote}</div>
        </Link>

        <Link href="/verification" className="card">
          <div className="stat-label">VERIFICATION QUEUE</div>
          <div className="stat-value">{8 + pendingKyc.length}</div>
          <div className="stat-sub">{pendingKyc.length} need a manual look</div>
        </Link>

        <Link href="/meetups" className="card">
          <div className="stat-label">AT CUT-OFF IN 3 H</div>
          <div className="stat-value">{d.atCutoff3h}</div>
          <div className="stat-sub">{d.atCutoffNote}</div>
        </Link>

        <Link href="/users" className="card">
          <div className="stat-label">ACCOUNTS PAUSED</div>
          <div className="stat-value">{d.accountsPaused}</div>
          <div className="stat-sub">{d.accountsPausedNote}</div>
        </Link>
      </div>

      {/* Row 2: 5 KPI cards */}
      <div className="grid-5">
        <div className="card">
          <div className="stat-label">MEETUPS PUBLISHED</div>
          <div className="stat-value">
            {d.meetupsPublished}
            <span className="delta-up">{d.meetupsDelta}</span>
          </div>
          <div className="stat-sub">{d.meetupsSplit}</div>
        </div>

        <div className="card">
          <div className="stat-label">FILL RATE</div>
          <div className="stat-value">
            {d.fillRatePct}%
            <span className="delta-up">{d.fillRateDelta}</span>
          </div>
          <div className="stat-sub">ratio full by cut-off</div>
        </div>

        <div className="card">
          <div className="stat-label">NO-SHOW RATE</div>
          <div className="stat-value">
            {d.noShowRatePct}%
            <span className="delta-up">{d.noShowDelta}</span>
          </div>
          <div className="stat-sub">under the 10% target</div>
        </div>

        <div className="card">
          <div className="stat-label">MUTUAL MATCHES</div>
          <div className="stat-value">
            {d.mutualMatches}
            <span className="delta-up">{d.mutualDelta}</span>
          </div>
          <div className="stat-sub">{d.matchesPerMeetup}</div>
        </div>

        <div className="card">
          <div className="stat-label">COUPONS USED</div>
          <div className="stat-value">{d.couponsUsed}</div>
          <div className="stat-sub">{d.couponsIssuedNote}</div>
        </div>
      </div>

      {/* Row 3: Charts side-by-side */}
      <div className="grid-2">
        <div className="card">
          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'baseline',
              marginBottom: 16,
            }}
          >
            <strong style={{ fontSize: 15 }}>New verified signups</strong>
            <span style={{ fontSize: 12, color: 'var(--muted)' }}>
              men vs women, by day
            </span>
          </div>

          <div
            style={{
              display: 'flex',
              alignItems: 'flex-end',
              justifyContent: 'space-between',
              gap: 12,
              height: 155,
              padding: '6px 10px 0',
            }}
          >
            {d.signups.map((s) => (
              <div
                key={s.day}
                style={{
                  flex: 1,
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: 8,
                  height: '100%',
                  justifyContent: 'flex-end',
                }}
              >
                <div
                  style={{
                    display: 'flex',
                    alignItems: 'flex-end',
                    gap: 4,
                    height: 118,
                  }}
                >
                  <div
                    title={`Men: ${s.men}`}
                    style={{
                      width: 11,
                      height: `${Math.round((s.men / maxSignup) * 100)}%`,
                      background: 'var(--purple-bar)',
                      borderRadius: '4px 4px 0 0',
                    }}
                  />
                  <div
                    title={`Women: ${s.women}`}
                    style={{
                      width: 11,
                      height: `${Math.round((s.women / maxSignup) * 100)}%`,
                      background: 'var(--orange-bar)',
                      borderRadius: '4px 4px 0 0',
                    }}
                  />
                </div>
                <span style={{ fontSize: 11.5, color: 'var(--muted)' }}>
                  {s.day}
                </span>
              </div>
            ))}
          </div>

          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              marginTop: 14,
              fontSize: 12,
            }}
          >
            <div style={{ display: 'flex', gap: 14, color: 'var(--text)' }}>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
                <span
                  style={{
                    width: 8,
                    height: 8,
                    borderRadius: 2,
                    background: 'var(--purple-bar)',
                  }}
                />
                Men {d.totalMenSignups}
              </span>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
                <span
                  style={{
                    width: 8,
                    height: 8,
                    borderRadius: 2,
                    background: 'var(--orange-bar)',
                  }}
                />
                Women {d.totalWomenSignups}
              </span>
            </div>
            <span style={{ color: 'var(--pink-dark)', fontWeight: 600 }}>
              {d.menPerWomanRatio}
            </span>
          </div>
        </div>

        <div className="card">
          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'baseline',
              marginBottom: 14,
            }}
          >
            <strong style={{ fontSize: 15 }}>Meetup funnel</strong>
            <span style={{ fontSize: 12, color: 'var(--muted)' }}>
              published this week
            </span>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            {d.funnel.map((step) => (
              <div key={step.label}>
                <div
                  style={{
                    display: 'flex',
                    justifyContent: 'space-between',
                    fontSize: 12.5,
                    marginBottom: 4,
                  }}
                >
                  <span>{step.label}</span>
                  <span>
                    <strong>{step.count}</strong>{' '}
                    <span style={{ color: 'var(--muted)' }}>{step.pct}%</span>
                  </span>
                </div>
                <div
                  style={{
                    height: 8,
                    borderRadius: 999,
                    background: '#f0ebf5',
                    overflow: 'hidden',
                  }}
                >
                  <div
                    style={{
                      width: `${step.pct}%`,
                      height: '100%',
                      borderRadius: 999,
                      background: 'var(--pink)',
                    }}
                  />
                </div>
              </div>
            ))}
          </div>

          <div
            style={{
              fontSize: 12,
              color: 'var(--muted)',
              marginTop: 14,
            }}
          >
            {d.funnelNote}
          </div>
        </div>
      </div>

      {/* Row 4: Spots this week */}
      <div className="table-card">
        <div
          style={{
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            padding: '16px 18px 8px',
          }}
        >
          <strong style={{ fontSize: 15 }}>Spots this week</strong>
          <Link
            href="/venues"
            style={{ fontSize: 12.5, fontWeight: 600, color: 'var(--pink-dark)' }}
          >
            All venues
          </Link>
        </div>
        <table className="data-table">
          <thead>
            <tr>
              <th>Spot</th>
              <th>Meetups</th>
              <th>Filled</th>
              <th>No-shows</th>
              <th>Matches</th>
              <th>Partner</th>
            </tr>
          </thead>
          <tbody>
            {filteredSpots.map((row) => (
              <tr key={row.spot}>
                <td>
                  <strong>{row.spot}</strong>
                </td>
                <td>{row.meetups}</td>
                <td>{row.filledPct}%</td>
                <td>{row.noShows}</td>
                <td>{row.matches}</td>
                <td>{row.partnerText}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </AdminShell>
  );
}
