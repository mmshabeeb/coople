import { NextResponse } from 'next/server';
import { handleForceCancelMeetup } from '@/server/adminBackend';

export async function POST(
  _req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const updated = await handleForceCancelMeetup(id);
  if (!updated) {
    return NextResponse.json({ error: 'Meetup not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
