// Vendor-agnostic KYC verification edge function.
// Supports DigiLocker / HyperVerge / IDfy via Supabase secrets:
//   KYC_VENDOR, KYC_WEBHOOK_SECRET, SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY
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
  const payload = JSON.parse(rawBody);
  const service = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const vendorSecret = Deno.env.get("KYC_WEBHOOK_SECRET");
  const sig = req.headers.get("X-KYC-Signature");

  let targetUserId = payload.user_id as string | undefined;
  if (vendorSecret && sig) {
    const expected = await hmacHex(vendorSecret, rawBody);
    if (expected !== sig) return new Response("Invalid signature", { status: 401 });
  } else {
    const auth = req.headers.get("Authorization");
    if (!auth) return new Response("Unauthorized", { status: 401 });
    const userClient = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: auth } } },
    );
    const { data } = await userClient.auth.getUser();
    if (!data?.user) return new Response("Unauthorized", { status: 401 });
    targetUserId = data.user.id;
    if (!payload.vendor_ref || !payload.verified) {
      return new Response(
        JSON.stringify({ status: "pending", vendor: Deno.env.get("KYC_VENDOR") ?? "digilocker" }),
        { headers: { "Content-Type": "application/json" } },
      );
    }
  }

  const { error } = await service.rpc("service_set_kyc_verified", {
    p_user: targetUserId,
    p_vendor: payload.vendor ?? Deno.env.get("KYC_VENDOR") ?? "digilocker",
    p_vendor_ref: payload.vendor_ref,
    p_gender: payload.gender,
    p_dob: payload.dob,
  });

  if (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  return new Response(JSON.stringify({ verified: true }), {
    headers: { "Content-Type": "application/json" },
  });
});
