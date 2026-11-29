'use client';

import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import type { AdminSnapshot } from '@/server/types';

interface AdminContextValue {
  data: AdminSnapshot | null;
  searchQuery: string;
  setSearchQuery: (q: string) => void;
  toast: string | null;
  mutate: (url: string, body: unknown, message: string) => Promise<void>;
}

const AdminContext = createContext<AdminContextValue>({
  data: null,
  searchQuery: '',
  setSearchQuery: () => {},
  toast: null,
  mutate: async () => {},
});

export function AdminProvider({ children }: { children: React.ReactNode }) {
  const [data, setData] = useState<AdminSnapshot | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [toast, setToast] = useState<string | null>(null);

  const showToast = useCallback((msg: string) => {
    setToast(msg);
    setTimeout(() => setToast((cur) => (cur === msg ? null : cur)), 2800);
  }, []);

  useEffect(() => {
    fetch('/api/admin/state')
      .then((r) => r.json())
      .then((json: AdminSnapshot) => setData(json))
      .catch(() => {});
  }, []);

  const mutate = useCallback(
    async (url: string, body: unknown, message: string) => {
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      if (res.ok) {
        const updated = (await res.json()) as AdminSnapshot;
        setData(updated);
        showToast(message);
      } else {
        showToast('Action failed — check server logs');
      }
    },
    [showToast]
  );

  return (
    <AdminContext.Provider
      value={{ data, searchQuery, setSearchQuery, toast, mutate }}
    >
      {children}
      {toast && <div className="toast">{toast}</div>}
    </AdminContext.Provider>
  );
}

export function useAdmin() {
  return useContext(AdminContext);
}
