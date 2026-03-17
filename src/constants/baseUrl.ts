// 같은 Next.js 서버 내 Route Handler를 직접 호출
// 외부 API 서버가 분리된 경우 NEXT_PUBLIC_API_ENDPOINT 환경변수로 오버라이드 가능
export const baseUrl = process.env.NEXT_PUBLIC_API_ENDPOINT ?? '/api'
