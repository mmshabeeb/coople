import { NextResponse } from 'next/server';
import { getStore } from '@/server/adminBackend';

export const dynamic = 'force-dynamic';

export async function GET() {
  return NextResponse.json(getStore());
}
