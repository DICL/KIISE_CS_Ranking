import { NextRequest, NextResponse } from 'next/server'
import { getPublications } from '@/lib/conferences'

export async function GET(req: NextRequest, { params }: { params: { id: string } }) {
  try {
    const id         = parseInt(params.id)
    const s          = req.nextUrl.searchParams
    const sort       = (s.get('sort') ?? 'year') as 'alphabet' | 'year'
    const fromyear   = parseInt(s.get('fromyear') ?? '2014')
    const toyear     = parseInt(s.get('toyear')   ?? String(new Date().getFullYear()))
    const pageNumber = parseInt(s.get('pageNumber') ?? '1')
    const pageSize   = parseInt(s.get('pageSize')   ?? '5')

    const data = await getPublications(id, { sort, fromyear, toyear, pageNumber, pageSize })
    return NextResponse.json(data)
  } catch (e) {
    console.error(e)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
