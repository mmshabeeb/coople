import { NextResponse } from 'next/server';
import { handleReportAction } from '@/server/adminBackend';

export async function POST(
  req: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const body = (await req.json()) as {
    action: 'pause' | 'warn' | 'no_action' | 'call';
  };
  const updated = await handleReportAction(id, body.action);
  if (!updated) {
    return NextResponse.json({ error: 'Report not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
