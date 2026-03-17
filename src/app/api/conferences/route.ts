import { NextRequest, NextResponse } from 'next/server'
import { getConferences } from '@/lib/conferences'
import { Category, Grade } from '@prisma/client'

export async function GET(req: NextRequest) {
  try {
    const s = req.nextUrl.searchParams
    const grade = s.get('grade')?.toUpperCase() as Grade | undefined
    const categoryParam = s.getAll('category')
    const category = (categoryParam.length ? categoryParam : []) as Category[]
    const fromyear = parseInt(s.get('fromyear') ?? '2014')
    const toyear   = parseInt(s.get('toyear')   ?? String(new Date().getFullYear()))
    const sort      = (s.get('sort') ?? 'percentage') as 'alphabet' | 'percentage'
    const country   = s.get('country') ?? 'kr'
    const pageNumber = parseInt(s.get('pageNumber') ?? '1')
    const pageSize   = parseInt(s.get('pageSize')   ?? '16')

    const data = await getConferences({ grade, category, fromyear, toyear, sort, country, pageNumber, pageSize })
    return NextResponse.json(data)
  } catch (e) {
    console.error(e)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
