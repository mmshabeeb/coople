import { NextResponse } from 'next/server';
import { handleVenueAction } from '@/server/adminBackend';

export async function POST(
  req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const body = (await req.json()) as {
    action: 'toggle_active' | 'add_spot' | 'save';
    spotName?: string;
    offerText?: string;
  };
  const updated = await handleVenueAction(Number(id), body.action, body);
  if (!updated) {
    return NextResponse.json({ error: 'Venue not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
