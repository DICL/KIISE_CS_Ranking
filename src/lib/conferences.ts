import { prisma } from './prisma'
import { Category, Grade } from '@prisma/client'

export const GRADE_YEAR_LATEST = 2024

export type ConferenceSort = 'alphabet' | 'percentage'
export type PublicationSort = 'alphabet' | 'year'

// ── GET /api/conferences ────────────────────────────────────────────────────

export interface GetConferencesParams {
  grade?: Grade
  category: Category[]
  fromyear: number
  toyear: number
  sort: ConferenceSort
  country: string
  pageNumber: number
  pageSize: number
}

export async function getConferences(params: GetConferencesParams) {
  const { grade, category, fromyear, toyear, sort, country, pageNumber, pageSize } = params

  const where = {
    category: { in: category },
    conferenceRatings: {
      some: {
        rating: {
          ...(grade ? { grade } : {}),
          year: { lte: GRADE_YEAR_LATEST },
        },
      },
    },
  }

  const [conferences, totalCount] = await Promise.all([
    prisma.conference.findMany({
      where,
      include: {
        conferenceRatings: { include: { rating: true } },
      },
      orderBy: sort === 'alphabet' ? { acronym: 'asc' } : undefined,
    }),
    prisma.conference.count({ where }),
  ])

  // 각 학회별 통계 (연도 필터 적용)
  const conferencesWithStats = await Promise.all(
    conferences.map(async (conf) => {
      const statistics = await prisma.statistics.groupBy({
        by: ['country'],
        where: { conferenceId: conf.id, year: { gte: fromyear, lte: toyear } },
        _sum: { count: true },
      })
      return { ...conf, statistics }
    })
  )

  // DTO 변환
  let dtos = conferencesWithStats.map((conf) => {
    const totalPubs = conf.statistics.reduce((s, r) => s + (r._sum.count ?? 0), 0)
    const koreaCount = conf.statistics.find((r) => r.country === 'kr')?._sum.count ?? 0
    const filterCount = conf.statistics.find((r) => r.country === country)?._sum.count ?? 0

    return {
      id: conf.id,
      acronym: conf.acronym,
      category: conf.category,
      ratings: conf.conferenceRatings.map((cr) => ({
        year: cr.rating.year,
        grade: cr.rating.grade,
      })),
      koreaPublicationCount: koreaCount,
      koreaPublicationProportion: totalPubs ? parseFloat(((koreaCount / totalPubs) * 100).toFixed(2)) : 0,
      filterPublicationCount: filterCount,
      filterPublicationProportion: totalPubs ? parseFloat(((filterCount / totalPubs) * 100).toFixed(2)) : 0,
      totalPublicationCount: totalPubs,
      publicationInfo: conf.statistics
        .map((r) => ({ country: r.country, count: r._sum.count ?? 0 }))
        .sort((a, b) => b.count - a.count)
        .slice(0, 5),
    }
  })

  // percentage 정렬은 통계 계산 후에 적용
  if (sort === 'percentage') {
    dtos = dtos.sort((a, b) => b.filterPublicationProportion - a.filterPublicationProportion)
  }

  const paginated = dtos.slice((pageNumber - 1) * pageSize, pageNumber * pageSize)

  return {
    pageNumber,
    pageSize,
    totalElements: totalCount,
    totalPages: Math.ceil(totalCount / pageSize),
    data: paginated,
  }
}

// ── GET /api/conferences/[id] ───────────────────────────────────────────────

export async function getConference(id: number, fromyear: number, toyear: number) {
  const [conference, statistics] = await Promise.all([
    prisma.conference.findUnique({
      where: { id },
      include: { conferenceRatings: { include: { rating: true } } },
    }),
    prisma.statistics.groupBy({
      by: ['country'],
      where: { conferenceId: id, year: { gte: fromyear, lte: toyear } },
      _sum: { count: true },
    }),
  ])

  if (!conference) return null

  const totalPubs = statistics.reduce((s, r) => s + (r._sum.count ?? 0), 0)

  return {
    id: conference.id,
    acronym: conference.acronym,
    fullName: conference.fullName,
    category: conference.category,
    ratings: conference.conferenceRatings.map((cr) => ({
      year: cr.rating.year,
      grade: cr.rating.grade,
    })),
    proportions: statistics.map((r) => ({
      country: r.country,
      proportion: totalPubs ? parseFloat(((( r._sum.count ?? 0) / totalPubs) * 100).toFixed(2)) : 0,
    })),
  }
}

// ── GET /api/conferences/[id]/publications ──────────────────────────────────

export async function getPublications(
  conferenceId: number,
  params: { sort: PublicationSort; fromyear: number; toyear: number; pageNumber: number; pageSize: number }
) {
  const { sort, fromyear, toyear, pageNumber, pageSize } = params

  const orderBy =
    sort === 'alphabet' ? { title: 'asc' as const } :
    sort === 'year'     ? { year:  'desc' as const } : {}

  const where = { conferenceId, year: { gte: fromyear, lte: toyear } }

  const [publications, totalCount] = await Promise.all([
    prisma.publication.findMany({
      where,
      orderBy,
      skip: (pageNumber - 1) * pageSize,
      take: pageSize,
    }),
    prisma.publication.count({ where }),
  ])

  return {
    pageNumber,
    pageSize,
    totalElements: totalCount,
    totalPages: Math.ceil(totalCount / pageSize),
    data: publications.map((p) => ({
      id: p.id,
      title: p.title,
      author: p.author,
      year: p.year,
    })),
  }
}
