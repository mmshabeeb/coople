'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAdmin } from './AdminProvider';

function NavIcon({ kind }: { kind: string }) {
  switch (kind) {
    case 'dashboard':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <rect x="3" y="3" width="7" height="7" rx="1.5" />
          <rect x="14" y="3" width="7" height="7" rx="1.5" />
          <rect x="3" y="14" width="7" height="7" rx="1.5" />
          <rect x="14" y="14" width="7" height="7" rx="1.5" />
        </svg>
      );
    case 'reports':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <path d="M5 4v17M5 4h11l-2 4 2 4H5" />
        </svg>
      );
    case 'verification':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <path d="M12 3l8 3v6c0 5-3.4 8.5-8 10-4.6-1.5-8-5-8-10V6l8-3z" />
          <path d="M9 12l2 2 4-4" />
        </svg>
      );
    case 'meetups':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <rect x="3" y="5" width="18" height="16" rx="2" />
          <path d="M3 10h18M8 3v4M16 3v4" />
        </svg>
      );
    case 'users':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <circle cx="9" cy="8" r="3.5" />
          <path d="M3 20c.8-3 3.2-5 6-5s5.2 2 6 5" />
          <circle cx="17" cy="9" r="2.5" />
          <path d="M17 14c2.3 0 4 1.6 4.5 4" />
        </svg>
      );
    case 'venues':
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <path d="M12 21s-6.5-5.6-6.5-10.5a6.5 6.5 0 1 1 13 0C18.5 15.4 12 21 12 21z" />
          <circle cx="12" cy="10.5" r="2.2" />
        </svg>
      );
    default:
      return (
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.9">
          <path d="M4 7h10M18 7h2M4 12h4M12 12h8M4 17h12M20 17h0" />
          <circle cx="16" cy="7" r="2" />
          <circle cx="10" cy="12" r="2" />
          <circle cx="18" cy="17" r="2" />
        </svg>
      );
  }
}

export function AdminShell({
  eyebrow,
  title,
  children,
}: {
  eyebrow: string;
  title: string;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const { data, searchQuery, setSearchQuery } = useAdmin();

  const openReportsCount = data
    ? data.reports.filter((r) => r.status === 'Open').length
    : 3;
  const pendingKycCount = data
    ? 8 + data.verifications.filter((v) => v.status === 'pending').length
    : 12;

  const nav = [
    { href: '/', label: 'Dashboard', icon: 'dashboard' },
    {
      href: '/reports',
      label: 'Reports',
      icon: 'reports',
      badge: openReportsCount,
    },
    {
      href: '/verification',
      label: 'Verification',
      icon: 'verification',
      badge: pendingKycCount,
    },
    { href: '/meetups', label: 'Meetups', icon: 'meetups' },
    { href: '/users', label: 'Users', icon: 'users' },
    { href: '/venues', label: 'Venues & spots', icon: 'venues' },
    { href: '/vibes', label: 'Vibes & settings', icon: 'vibes' },
  ];

  return (
    <div className="admin-shell">
      <aside className="sidebar">
        <div className="sidebar-brand">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/coople-mark.svg" alt="" width={26} height={26} />
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src="/coople-wordmark-transparent.png"
            alt="coople"
            height={20}
            style={{ width: 'auto' }}
          />
          <span className="admin-pill">Admin</span>
        </div>

        <nav className="sidebar-nav">
          {nav.map((item) => {
            const active =
              item.href === '/'
                ? pathname === '/'
                : pathname.startsWith(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`nav-item ${active ? 'active' : ''}`}
              >
                <NavIcon kind={item.icon} />
                <span>{item.label}</span>
                {item.badge !== undefined && item.badge > 0 && (
                  <span className="nav-badge">{item.badge}</span>
                )}
              </Link>
            );
          })}
        </nav>

        <div className="sidebar-footer">
          <div>
            Calicut · Safety on-call: <strong>Afsal</strong>
          </div>
          <div>Signed in as Shabeeb (owner)</div>
        </div>
      </aside>

      <main className="main-area">
        <header className="top-header">
          <div>
            <div className="eyebrow">{eyebrow}</div>
            <h1 className="page-title">{title}</h1>
          </div>
          <label className="search-box">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="11" cy="11" r="7" />
              <path d="M20 20l-3.5-3.5" />
            </svg>
            <input
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Search users, meetups, venues"
              aria-label="Search users, meetups, venues"
            />
          </label>
        </header>
        {children}
      </main>
    </div>
  );
}
