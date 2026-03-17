import { NextRequest, NextResponse } from 'next/server'
import { isAdmin } from '@/lib/auth'

export async function GET(req: NextRequest) {
  if (!isAdmin(req)) return NextResponse.json({ message: '인증 실패' }, { status: 401 })
  const csv = 'name,country\nJohn Doe,usa\nJane Smith,south korea'
  return new NextResponse(csv, {
    headers: {
      'Content-Type': 'text/csv',
      'Content-Disposition': 'attachment; filename="example-authors.csv"',
    },
  })
}
