import { createClient, type SupabaseClient } from '@supabase/supabase-js';

export function getAdminClient(): SupabaseClient | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const serviceRole = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (
    !url ||
    !serviceRole ||
    url.includes('YOUR_PROJECT_REF') ||
    serviceRole.includes('YOUR_SUPABASE_SERVICE_ROLE_KEY')
  ) {
    return null;
  }
  return createClient(url, serviceRole, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export interface DashboardMetrics {
  total_users: number;
  verified_users: number;
  pending_kyc_count: number;
  total_meetups: number;
  open_or_full_meetups: number;
  fill_rate_pct: number;
  men_confirmed_total: number;
  women_confirmed_total: number;
  no_show_rate_pct: number;
  match_rate_pct: number;
  open_urgent_reports: number;
}

export const PREVIEW_METRICS: DashboardMetrics = {
  total_users: 248,
  verified_users: 214,
  pending_kyc_count: 3,
  total_meetups: 64,
  open_or_full_meetups: 14,
  fill_rate_pct: 82.4,
  men_confirmed_total: 102,
  women_confirmed_total: 98,
  no_show_rate_pct: 4.5,
  match_rate_pct: 41.2,
  open_urgent_reports: 1,
};
