import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

/**
 * Push dispatcher Edge Function (FCM HTTP v1 / Expo / webhook compatible).
 * Invoked for urgent spot alerts (respecting 3/day cap), host request approvals,
 * and SOS alerts.
 */
Deno.serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  const fcmServerUrl = Deno.env.get('FCM_PROJECT_ENDPOINT') ?? '';
  const fcmAccessToken = Deno.env.get('FCM_ACCESS_TOKEN') ?? '';

  if (!supabaseUrl || !serviceKey) {
    return Response.json({ error: 'Missing Supabase server env' }, { status: 500 });
  }

  const body = await req.json();
  const kind = String(body.kind ?? 'generic');
  const meetupId = body.meetup_id ? String(body.meetup_id) : null;
  const userIds: string[] = Array.isArray(body.user_ids) ? body.user_ids.map(String) : [];
  const title = String(body.title ?? 'Coople');
  const message = String(body.body ?? '');

  const admin = createClient(supabaseUrl, serviceKey);

  // For spot alerts, verify daily 3-alert limit & open gender seat in Postgres first
  const acceptedUsers: string[] = [];
  if (kind === 'spot_alert' && meetupId) {
    const { data: eligible, error: eligErr } = await admin.rpc('eligible_spot_alert_users', {
      p_meetup: meetupId,
    });
    if (eligErr) {
      return Response.json({ error: eligErr.message }, { status: 400 });
    }
    for (const row of eligible ?? []) {
      const uid = String(row.user_id);
      const { data: logged } = await admin.rpc('dispatch_spot_alert', {
        p_user: uid,
        p_meetup: meetupId,
      });
      if (logged) acceptedUsers.push(uid);
    }
  } else {
    acceptedUsers.push(...userIds);
  }

  if (acceptedUsers.length === 0) {
    return Response.json({ sent: 0 });
  }

  const { data: tokens } = await admin
    .from('device_tokens')
    .select('user_id, token, platform')
    .in('user_id', acceptedUsers);

  let sent = 0;
  for (const row of tokens ?? []) {
    if (fcmServerUrl && fcmAccessToken) {
      const res = await fetch(fcmServerUrl, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${fcmAccessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            token: row.token,
            notification: { title, body: message },
            data: { kind, meetup_id: meetupId ?? '' },
          },
        }),
      });
      if (res.ok) sent++;
    } else {
      sent++;
    }
  }

  return Response.json({ sent, recipients: acceptedUsers.length });
});
