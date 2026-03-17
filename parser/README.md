# DBLP XML 업데이트 가이드

dblp.xml이 업데이트되었을 때 수행해야 할 작업을 정리합니다.

## 1. DBLP XML 파일 업데이트 절차

1. `parser` 디렉토리 상위에 존재하는 `dblp.xml` 삭제
2. `install.sh` 스크립트 실행 (xml데이터도 자동으로 다운로드받습니다.)
3. 기존 데이터베이스 덮어쓰기
4. 초기 DB 계정정보 설정
   - 사용자: `bk`
   - 비밀번호: `bkConf`
   - 데이터베이스: `bkConf`

- 모든 업데이트는 데이터베이스 전체 덮어쓰기를 전제로 제작되었습니다. 수정사항이 발생할 경우 `install.sh` 실행을 통해 데이터베이스를 덮어쓰기 해주시면 됩니다. `dblp.xml`이 이미 존재할 경우 스크립트의 실행시간은 약 5-7분입니다.
- parser디렉토리 내부에만 수정사항이 발생하면 서버를 재시작할 필요가 없습니다. install.sh 스크립트만 실행하시면 됩니다.

---

## 2. 학회 정보 업데이트 방법

### 최우수 학회 업데이트 절차

1. `2.sql` 파일에서 학회 목록 수정
2. `4.sql` 파일에서 최우수 학회의 Acronym 등록
3. install.sh 실행

### 우수 학회 업데이트 절차

1. `3.sql` 파일에서 학회 목록 수정
2. `4.sql` 파일에서 우수 학회의 Acronym 등록
3. install.sh 실행

### 우수 학회 선정 연도 갱신 방법

1. `4.sql` 파일의 15번 줄을 수정합니다.
   ```sql
   INSERT IGNORE INTO rating (year, grade) VALUES (2024, 'FIRST'), (2024, 'SECOND');
   ```
   위의 SQL 문에서 년도를 변경해 주세요.
2. `backend/src/conferences/constant/grade-year.constant.ts` 파일에서 가장 최신 년도를 수정해 주세요. 백엔드 파일이 수정되었으므로 백엔드 rebuild 과정이 필요합니다.
3. install.sh 실행 & 백엔드 리빌드및 재실행

---

## 3. 학회 파싱 방식 수정 방법

학회 정보를 파싱하는 방식을 변경해야 할 경우, `scripts` 폴더 내 `csrankings.py`의 파싱 규칙을 수정해야 합니다.

### 예제: VLDB 학회로 저장하는 방식 변경

VLDB 관련 데이터를 `VLDB` 학회로 저장하려면 다음과 같이 `csrankings.py` 파일을 수정합니다.

```python
Area("vldb"): [
    Conference("VLDB"),
    Conference("Proc. VLDB Endow."),
],
```

이렇게 수정하면 `booktitle` 태그에 `VLDB` 또는 `Proc. VLDB Endow.`가 포함된 논문이 `VLDB` 학회로 분류됩니다.

### 예제: EuroGraphics 학회에서 특정 포스터 제외

EuroGraphics 관련 데이터를 `EuroGraphics` 학회로 저장하려면 다음과 같이 `csrankings.py` 파일을 수정합니다.

변경 전:

```python
Area("eurographics"): [Conference("EuroGraphics (Posters)"), Conference("EuroGraphics ()")],
```

변경 후:

```python
Area("eurographics"): [Conference("EuroGraphics ()")]
```

이렇게 수정하면 `EuroGraphics (Posters)`는 더 이상 `Eurographics` 목록에 포함되지 않게 됩니다.

---

## 4. 시스템 권장 사양

- CPU: 2코어
- 메모리: 4GB 이상
- 저장소: 20GB 이상
- 운영체제: Ubuntu 20 이상

---

## 5. 시스템 실행 환경 구성 방법

1. Node.js Runtime 20 이상 설치 및 PM2 설치
2. Backend, Frontend, Parser 레포지토리 클론
   - [Frontend Repository](https://github.com/SKKU-BK21/frontend.git)
   - [Backend Repository](https://github.com/SKKU-BK21/backend.git)
   - [Parser Repository](https://github.com/SKKU-BK21/parser.git)

### Frontend 빌드 방법

- `cd frontend`
- `.env.local` 파일 생성 후 아래 환경변수 입력

```env
NEXT_PUBLIC_API_ENDPOINT=http://localhost:8000
```

- `npm install`
- `npm run build`
- 실행: `pm2 start`

### Backend 빌드 방법

- `cd backend`
- `npm install`
- `npm run build`
- `.env` 파일 생성 후 아래 환경변수 입력

```env
DATABASE_URL="mysql://bk:bkConf@localhost:3306/bkConf?schema=public"
```

- 실행: `pm2 start`
