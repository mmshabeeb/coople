import { NextResponse } from 'next/server';
import { handleUserAction } from '@/server/adminBackend';

export async function POST(
  req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const body = (await req.json()) as {
    action: 'remove_strike' | 'reset_verification' | 'pause_30d';
  };
  const updated = await handleUserAction(id, body.action);
  if (!updated) {
    return NextResponse.json({ error: 'User not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
