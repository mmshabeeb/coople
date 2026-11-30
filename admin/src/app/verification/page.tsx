'use client';

import { AdminShell } from '@/components/AdminShell';
import { useAdmin } from '@/components/AdminProvider';

export default function VerificationPage() {
  const { data, searchQuery, mutate } = useAdmin();

  if (!data) {
    return (
      <AdminShell eyebrow="TRUST" title="Verification queue">
        <div className="card">Loading verification queue…</div>
      </AdminShell>
    );
  }

  const q = searchQuery.trim().toLowerCase();
  const pending = data.verifications.filter(
    (v) =>
      v.status === 'pending' &&
      (!q || v.name.toLowerCase().includes(q) || v.flag.toLowerCase().includes(q))
  );

  return (
    <AdminShell eyebrow="TRUST" title="Verification queue">
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: 10,
          flexWrap: 'wrap',
          marginBottom: 16,
          fontSize: 13,
        }}
      >
        <span className="chip chip-grey">
          <strong>{8 + pending.length} waiting</strong>
        </span>
        <span style={{ fontWeight: 600 }}>
          {data.autoPassedToday} auto-passed today
        </span>
        <span style={{ color: 'var(--muted)' }}>
          Selfie + ID results come from the KYC vendor. We never store ID numbers or ID images.
        </span>
      </div>

      {pending.length === 0 ? (
        <div className="card">All manual verification reviews are clear!</div>
      ) : (
        <div className="grid-3">
          {pending.map((item) => (
            <div key={item.id} className="card">
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  marginBottom: 12,
                }}
              >
                <strong style={{ fontSize: 16 }}>
                  {item.name} · {item.age}
                </strong>
                <span
                  className={`chip ${
                    item.flagTone === 'pink' ? 'chip-pink' : 'chip-amber'
                  }`}
                >
                  {item.flag}
                </span>
              </div>

              {item.selfieImages && item.selfieImages.length > 0 ? (
                <div style={{ marginBottom: 14 }}>
                  <div
                    style={{
                      display: 'grid',
                      gridTemplateColumns: 'repeat(2, 1fr)',
                      gap: 8,
                    }}
                  >
                    {item.selfieImages.map((img, idx) => (
                      <div key={idx} style={{ position: 'relative' }}>
                        {/* eslint-disable-next-line @next/next/no-img-element */}
                        <img
                          src={img.url}
                          alt={`${item.name} ${img.label}`}
                          style={{
                            width: '100%',
                            height: 120,
                            objectFit: 'cover',
                            borderRadius: 10,
                            background: '#12081b',
                          }}
                        />
                        <span
                          style={{
                            position: 'absolute',
                            left: 6,
                            bottom: 6,
                            padding: '2px 6px',
                            borderRadius: 6,
                            fontSize: 10.5,
                            fontWeight: 600,
                            background: 'rgba(18, 8, 27, 0.85)',
                            color: '#fff',
                            textTransform: 'capitalize',
                          }}
                        >
                          {img.label}
                        </span>
                      </div>
                    ))}
                  </div>
                  {item.challenges && (
                    <div
                      style={{
                        fontSize: 11.5,
                        color: 'var(--muted)',
                        marginTop: 6,
                      }}
                    >
                      Auto-deleted after 30 days · Validated:{' '}
                      <strong>{item.challenges}</strong>
                    </div>
                  )}
                </div>
              ) : item.videoUrl ? (
                <div style={{ marginBottom: 14 }}>
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img
                    src={item.videoUrl}
                    alt={`Selfie for ${item.name}`}
                    style={{
                      width: '100%',
                      maxHeight: 220,
                      objectFit: 'cover',
                      borderRadius: 12,
                      background: '#12081b',
                    }}
                  />
                  {item.challenges && (
                    <div
                      style={{
                        fontSize: 11.5,
                        color: 'var(--muted)',
                        marginTop: 6,
                      }}
                    >
                      Head moves validated: <strong>{item.challenges}</strong>
                    </div>
                  )}
                </div>
              ) : (
                <div
                  style={{
                    display: 'grid',
                    gridTemplateColumns: 'repeat(4, 1fr)',
                    gap: 8,
                    marginBottom: 14,
                  }}
                >
                  <div
                    style={{
                      height: 82,
                      borderRadius: 10,
                      background: '#1c092c',
                      color: '#ffffff',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      textAlign: 'center',
                      fontSize: 11.5,
                      fontWeight: 600,
                      padding: 6,
                    }}
                  >
                    Live
                    <br />
                    selfie
                  </div>
                  {item.photoScores.map((score, i) => {
                    const low = score < 60;
                    return (
                      <div
                        key={i}
                        style={{
                          height: 82,
                          borderRadius: 10,
                          background: '#ede7f3',
                          border: low
                            ? '1.5px solid var(--danger-border)'
                            : '1px solid transparent',
                          display: 'flex',
                          alignItems: 'flex-end',
                          justifyContent: 'center',
                          paddingBottom: 6,
                        }}
                      >
                        <span
                          className={`chip ${low ? 'chip-pink' : 'chip-green'}`}
                          style={{ padding: '2px 7px', fontSize: 11 }}
                        >
                          {score}%
                        </span>
                      </div>
                    );
                  })}
                </div>
              )}

              <div
                style={{
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 5,
                  fontSize: 12.5,
                  marginBottom: 14,
                }}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--muted)' }}>ID check</span>
                  <strong>{item.idCheck}</strong>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--muted)' }}>Gender on ID</span>
                  <strong>{item.genderOnId}</strong>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                  <span style={{ color: 'var(--muted)' }}>Age from ID</span>
                  <strong>{item.ageFromId}</strong>
                </div>
              </div>

              <div style={{ display: 'flex', gap: 8 }}>
                <button
                  type="button"
                  className="btn-pink"
                  style={{ flex: 1 }}
                  onClick={() =>
                    mutate(
                      `/api/admin/verification/${item.id}`,
                      { action: 'approve' },
                      `${item.name} approved`
                    )
                  }
                >
                  Approve
                </button>
                <button
                  type="button"
                  className="btn-outline"
                  onClick={() =>
                    mutate(
                      `/api/admin/verification/${item.id}`,
                      { action: 'ask_new_selfie' },
                      `Asked ${item.name} for a fresh selfie`
                    )
                  }
                >
                  Ask new selfie
                </button>
                <button
                  type="button"
                  className="btn-outline"
                  onClick={() =>
                    mutate(
                      `/api/admin/verification/${item.id}`,
                      { action: 'reject' },
                      `${item.name} rejected`
                    )
                  }
                >
                  Reject
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </AdminShell>
  );
}
