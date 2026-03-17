import { NextRequest, NextResponse } from 'next/server'
import { isAdmin } from '@/lib/auth'
import { regenerateStatistics } from '@/lib/admin'

export async function POST(req: NextRequest) {
  try {
    if (!isAdmin(req)) return NextResponse.json({ success: false, message: '인증 실패' }, { status: 401 })
    await regenerateStatistics()
    return NextResponse.json({ success: true, message: 'Statistics regenerated successfully' })
  } catch (e: any) {
    if (e.message === 'Already in progress')
      return NextResponse.json({ success: false, message: e.message }, { status: 409 })
    console.error(e)
    return NextResponse.json({ success: false, message: 'Failed to regenerate statistics' }, { status: 500 })
  }
}
