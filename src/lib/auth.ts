import { NextRequest } from 'next/server'

export function isAdmin(req: NextRequest): boolean {
  const pwd = process.env.ADMIN_PASSWORD
  if (!pwd) throw new Error('ADMIN_PASSWORD is not set')
  return req.headers.get('x-adminpwd') === pwd
}
