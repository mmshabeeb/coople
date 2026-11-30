import { NextResponse } from 'next/server';
import { getLiveStore } from '@/server/adminBackend';

export const dynamic = 'force-dynamic';

export async function GET() {
  return NextResponse.json(await getLiveStore());
}
