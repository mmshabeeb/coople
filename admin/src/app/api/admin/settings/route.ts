import { NextResponse } from 'next/server';
import { handleUpdateSetting } from '@/server/adminBackend';

export async function POST(req: Request) {
  const body = (await req.json()) as { key: string; valueInt: number };
  const updated = await handleUpdateSetting(body.key, Number(body.valueInt));
  if (!updated) {
    return NextResponse.json({ error: 'Setting not found' }, { status: 404 });
  }
  return NextResponse.json(updated);
}
