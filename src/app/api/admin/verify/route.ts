import { NextRequest, NextResponse } from 'next/server'
import { isAdmin } from '@/lib/auth'

export async function POST(req: NextRequest) {
  try {
    if (!isAdmin(req)) return NextResponse.json({ success: false, message: '인증 실패' }, { status: 401 })
    return NextResponse.json({ success: true })
  } catch (e: any) {
    return NextResponse.json({ success: false, message: e.message }, { status: 500 })
  }
}
