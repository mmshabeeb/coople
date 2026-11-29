// Creates a Razorpay deposit order for an 'approved' seat owned by the caller.
// Secrets: RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET
import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  const auth = req.headers.get("Authorization");
  if (!auth) return new Response("Unauthorized", { status: 401 });

  const { seat_id } = await req.json();
  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );

  const { data: userData } = await db.auth.getUser();
  if (!userData?.user) return new Response("Unauthorized", { status: 401 });

  const { data: seat } = await db
    .from("seats")
    .select("id, meetup_id, state")
    .eq("id", seat_id)
    .eq("user_id", userData.user.id)
    .maybeSingle();

  if (!seat || seat.state !== "approved") {
    return new Response(JSON.stringify({ error: "Seat is not waiting for a deposit" }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  const { data: amountInr } = await db.rpc("app_setting_int", {
    p_key: "deposit_inr",
    p_default: 99,
  });

  const keyId = Deno.env.get("RAZORPAY_KEY_ID")!;
  const keySecret = Deno.env.get("RAZORPAY_KEY_SECRET")!;
  const basic = btoa(`${keyId}:${keySecret}`);

  const orderRes = await fetch("https://api.razorpay.com/v1/orders", {
    method: "POST",
    headers: {
      Authorization: `Basic ${basic}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      amount: (amountInr ?? 99) * 100,
      currency: "INR",
      receipt: `seat_${seat_id}`,
      notes: { seat_id, meetup_id: seat.meetup_id, user_id: userData.user.id },
    }),
  });

  const order = await orderRes.json();
  if (!orderRes.ok) {
    return new Response(JSON.stringify({ error: order.error?.description ?? "Order failed" }), {
      status: 502,
      headers: { "Content-Type": "application/json" },
    });
  }

  return new Response(
    JSON.stringify({
      order_id: order.id,
      amount_inr: amountInr ?? 99,
      key_id: keyId,
    }),
    { headers: { "Content-Type": "application/json" } },
  );
});
