import { prisma } from './prisma'

// country name (영문) -> ISO 코드 매핑 (backend의 country-codes.ts에서 이전)
// 자주 쓰이는 것만 포함, 필요시 확장
export const COUNTRY_NAME_TO_CODE = new Map<string, string>([
  ['south korea', 'kr'], ['korea', 'kr'],
  ['united states', 'us'], ['usa', 'us'], ['united states of america', 'us'],
  ['china', 'cn'], ['canada', 'ca'], ['switzerland', 'ch'],
  ['germany', 'de'], ['israel', 'il'], ['hong kong', 'hk'],
  ['singapore', 'sg'], ['united kingdom', 'uk'], ['uk', 'uk'],
  ['japan', 'jp'], ['france', 'fr'], ['australia', 'au'],
  ['netherlands', 'nl'], ['india', 'in'], ['taiwan', 'tw'],
  ['italy', 'it'], ['spain', 'es'], ['sweden', 'se'],
])

export async function uploadAuthors(authors: { name: string; country: string }[]) {
  await prisma.$transaction(
    authors.map((a) =>
      prisma.author.upsert({
        where: { name: a.name },
        update: { country: a.country },
        create: a,
      })
    )
  )
}

let isRegenerating = false

export async function regenerateStatistics() {
  if (isRegenerating) throw new Error('Already in progress')
  isRegenerating = true
  try {
    await prisma.$executeRawUnsafe('TRUNCATE TABLE publication')
    await prisma.$executeRawUnsafe('TRUNCATE TABLE statistics')
    await prisma.$transaction([
      prisma.$executeRawUnsafe(`
        INSERT INTO publication (author, title, year, conferenceId)
        SELECT DISTINCT p.author, p.title, p.year, c.id
        FROM all_publication p
        LEFT JOIN author a ON p.author = a.name
        JOIN conference c ON LOWER(p.conference_acronym) = LOWER(c.acronym)
        WHERE a.country = 'kr' AND p.title IS NOT NULL
      `),
      prisma.$executeRawUnsafe(`
        INSERT INTO statistics (country, year, count, conferenceId)
        SELECT a.country, p.year, COUNT(*), c.id
        FROM all_publication p
        LEFT JOIN author a ON p.author = a.name
        JOIN conference c ON LOWER(p.conference_acronym) = LOWER(c.acronym)
        WHERE p.year IS NOT NULL
        GROUP BY a.country, p.year, c.id
        ON DUPLICATE KEY UPDATE count = statistics.count + VALUES(count)
      `),
    ])
  } finally {
    isRegenerating = false
  }
}
