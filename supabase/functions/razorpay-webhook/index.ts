// Razorpay webhook: verifies signature, calls service_mark_deposit_paid() (which runs
// confirm_seat() under row lock), and issues an immediate refund if the seat was lost in a race.
// Secrets: RAZORPAY_WEBHOOK_SECRET, RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET, SUPABASE_SERVICE_ROLE_KEY
import { createClient } from "npm:@supabase/supabase-js@2";

async function hmacHex(secret: string, body: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(body));
  return Array.from(new Uint8Array(sig)).map((b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req) => {
  const rawBody = await req.text();
  const sig = req.headers.get("X-Razorpay-Signature");
  const expected = await hmacHex(Deno.env.get("RAZORPAY_WEBHOOK_SECRET")!, rawBody);
  if (!sig || sig !== expected) {
    return new Response("Invalid signature", { status: 401 });
  }

  const event = JSON.parse(rawBody);
  if (event.event !== "payment.captured") {
    return new Response(JSON.stringify({ ignored: true }), {
      headers: { "Content-Type": "application/json" },
    });
  }

  const payment = event.payload.payment.entity;
  const seatId = payment.notes?.seat_id as string | undefined;
  if (!seatId) return new Response("Missing seat_id", { status: 400 });

  const service = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const amountInr = Math.round((payment.amount as number) / 100);
  const { data: outcome, error } = await service.rpc("service_mark_deposit_paid", {
    p_seat: seatId,
    p_order_id: payment.order_id,
    p_payment_id: payment.id,
    p_amount_inr: amountInr,
  });

  if (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 400 });
  }

  if (outcome === "refund_required") {
    const basic = btoa(
      `${Deno.env.get("RAZORPAY_KEY_ID")!}:${Deno.env.get("RAZORPAY_KEY_SECRET")!}`,
    );
    const refRes = await fetch(
      `https://api.razorpay.com/v1/payments/${payment.id}/refund`,
      {
        method: "POST",
        headers: {
          Authorization: `Basic ${basic}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ amount: payment.amount }),
      },
    );
    if (refRes.ok) {
      await service.rpc("service_mark_deposit_refunded", { p_seat: seatId });
    }
  }

  return new Response(JSON.stringify({ outcome }), {
    headers: { "Content-Type": "application/json" },
  });
});
