import { NextResponse } from 'next/server';
import { handleVerificationAction } from '@/server/adminBackend';

export async function POST(
  req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const body = (await req.json()) as {
    action: 'approve' | 'ask_new_selfie' | 'reject';
  };
  const updated = await handleVerificationAction(id, body.action);
  if (!updated) {
    return NextResponse.json(
      { error: 'Verification entry not found' },
      { status: 404 }
    );
  }
  return NextResponse.json(updated);
}
