import { NextRequest, NextResponse } from 'next/server'
import { isAdmin } from '@/lib/auth'
import { uploadAuthors, COUNTRY_NAME_TO_CODE } from '@/lib/admin'

export async function POST(req: NextRequest) {
  try {
    if (!isAdmin(req)) return NextResponse.json({ success: false, message: '인증 실패' }, { status: 401 })

    const formData = await req.formData()
    const file = formData.get('file') as File | null
    if (!file) return NextResponse.json({ success: false, message: 'CSV file is required' }, { status: 400 })

    const text = await file.text()
    const lines = text.split('\n').filter((l) => l.trim())
    if (lines.length <= 1) return NextResponse.json({ success: false, message: 'CSV must have at least one author' }, { status: 400 })

    const valid: { name: string; country: string }[] = []
    const failed: string[] = []

    for (const line of lines.slice(1)) {
      const [name, country] = line.split(',').map((s) => s.trim())
      if (!name || !country) { failed.push(name || line); continue }
      const code = COUNTRY_NAME_TO_CODE.get(country.toLowerCase())
      if (code) valid.push({ name, country: code })
      else failed.push(name)
    }

    if (valid.length > 0) await uploadAuthors(valid)

    return NextResponse.json({ success: true, message: `${valid.length} authors processed.`, failedAuthors: failed })
  } catch (e) {
    console.error(e)
    return NextResponse.json({ success: false, message: 'Server error' }, { status: 500 })
  }
}
