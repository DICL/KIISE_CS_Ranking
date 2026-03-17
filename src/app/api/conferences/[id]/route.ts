import { NextRequest, NextResponse } from 'next/server'
import { getConference } from '@/lib/conferences'

export async function GET(req: NextRequest, { params }: { params: { id: string } }) {
  try {
    const id       = parseInt(params.id)
    const s        = req.nextUrl.searchParams
    const fromyear = parseInt(s.get('fromyear') ?? '2014')
    const toyear   = parseInt(s.get('toyear')   ?? String(new Date().getFullYear()))

    const data = await getConference(id, fromyear, toyear)
    if (!data) return NextResponse.json({ error: 'Not found' }, { status: 404 })
    return NextResponse.json(data)
  } catch (e) {
    console.error(e)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
