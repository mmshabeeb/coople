// Returns a short-lived signed URL for a private `photos` bucket file
// ONLY when can_view_photo() returns true for the authenticated caller.
import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  const auth = req.headers.get("Authorization");
  if (!auth) return new Response("Unauthorized", { status: 401 });

  const { target_user_id, storage_path } = await req.json();
  const userClient = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );

  const { data: allowed, error } = await userClient.rpc("can_view_photo", {
    p_target_user: target_user_id,
    p_storage_path: storage_path,
  });

  if (error || allowed !== true) {
    return new Response(JSON.stringify({ error: "Photos unlock at the venue or after matching" }), {
      status: 403,
      headers: { "Content-Type": "application/json" },
    });
  }

  const service = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  const { data: signed, error: signErr } = await service.storage
    .from("photos")
    .createSignedUrl(storage_path, 300);

  if (signErr || !signed) {
    return new Response(JSON.stringify({ error: signErr?.message ?? "Could not sign photo URL" }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  return new Response(JSON.stringify({ signed_url: signed.signedUrl }), {
    headers: { "Content-Type": "application/json" },
  });
});
