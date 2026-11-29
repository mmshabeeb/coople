import { NextResponse } from 'next/server';
import { handleToggleVibe } from '@/server/adminBackend';

export async function POST(
  _req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const updated = await handleToggleVibe(Number(id));
  if (!updated) {
    return NextResponse.json({ error: 'Vibe not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
