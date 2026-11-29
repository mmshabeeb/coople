// Issues a LiveKit token for Tap & Talk, only while can_tap_talk() is true for this user
// (arrived inside the venue zone, not yet "We've met", within 30 min of the start).
// Secrets: LIVEKIT_URL, LIVEKIT_API_KEY, LIVEKIT_API_SECRET (supabase secrets set ...)
import { createClient } from "npm:@supabase/supabase-js@2";
import { AccessToken } from "npm:livekit-server-sdk@2";

Deno.serve(async (req) => {
  const auth = req.headers.get("Authorization");
  if (!auth) return new Response("Unauthorized", { status: 401 });

  const { meetup_id } = await req.json();
  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: auth } },
  });

  const { data: user } = await db.auth.getUser();
  if (!user?.user) return new Response("Unauthorized", { status: 401 });

  const { data: allowed, error } = await db.rpc("can_tap_talk", { p_meetup: meetup_id });
  if (error || allowed !== true) {
    return new Response(JSON.stringify({ error: "Tap & Talk opens when you reach the venue" }), { status: 403 });
  }

  const at = new AccessToken(Deno.env.get("LIVEKIT_API_KEY")!, Deno.env.get("LIVEKIT_API_SECRET")!, {
    identity: user.user.id,
    ttl: "40m",
  });
  // Voice only: publish microphone audio, subscribe to others. No data channel (no text).
  at.addGrant({ room: `meetup-${meetup_id}`, roomJoin: true, canPublish: true, canSubscribe: true, canPublishData: false });

  return new Response(JSON.stringify({ url: Deno.env.get("LIVEKIT_URL"), token: await at.toJwt() }), {
    headers: { "Content-Type": "application/json" },
  });
});
