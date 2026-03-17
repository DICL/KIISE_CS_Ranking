#!/bin/bash

# --- 0. 디렉토리 설정 ---
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
SQL_DIR="$SCRIPT_DIR/sqls"  # SQL 스크립트들이 위치한 폴더

#echo "$PARENT_DIR"

# --- 1. 상위 폴더에 dblp.xml과 dblp.dtd 존재 여부 확인 ---
if [[ ! -f "$PARENT_DIR/dblp.xml" || ! -f "$PARENT_DIR/dblp.dtd" ]]; then
    echo "상위 폴더에 dblp.xml 또는 dblp.dtd 파일이 존재하지 않습니다."
    read -p "최신 dblp.xml (및 dblp.dtd)를 다운로드 하시겠습니까? (y/n): " download_choice
    if [[ "$download_choice" != "y" && "$download_choice" != "Y" ]]; then
        echo "필수 파일이 존재하지 않습니다. 스크립트를 종료합니다."
        exit 1
    fi
    # dblp.xml.gz 다운로드 및 압축 해제
    echo "dblp.xml.gz 다운로드 중..."
    wget -O "$PARENT_DIR/dblp.xml.gz" "https://dblp.org/xml/dblp.xml.gz" || { echo "dblp.xml.gz 다운로드 실패"; exit 1; }
    
    echo "dblp.xml.gz 압축 해제 중..."
    gunzip -f "$PARENT_DIR/dblp.xml.gz" || { echo "dblp.xml.gz 압축 해제 실패"; exit 1; }
    
    # dblp.dtd 다운로드
    echo "dblp.dtd 다운로드 중..."
    wget -O "$PARENT_DIR/dblp.dtd" "https://dblp.org/xml/dblp.dtd" || { echo "dblp.dtd 다운로드 실패"; exit 1; }
fi

# --- 2. 로컬 MySQL 로그인 및 데이터베이스 이름 입력 ---
read -p "MySQL 사용자 이름을 입력하세요: " DB_USER
read -s -p "MySQL 비밀번호를 입력하세요: " DB_PASS
echo ""
read -p "사용할 데이터베이스 이름을 입력하세요: " DB_NAME

# MySQL 로그인 테스트
mysql -u "$DB_USER" -p"$DB_PASS" -e "quit" 2>/dev/null || { echo "MySQL 로그인 실패: 제공된 자격 증명으로 접속할 수 없습니다."; exit 1; }

# --- 3. 데이터베이스 존재 여부 확인 및 삭제 ---
DB_EXISTS=$(mysql -u "$DB_USER" -p"$DB_PASS" -sse "SHOW DATABASES LIKE '$DB_NAME';")
if [[ "$DB_EXISTS" == "$DB_NAME" ]]; then
    read -p "$DB_NAME 데이터베이스가 이미 존재합니다. 삭제하시겠습니까? (y/n): " drop_choice
    if [[ "$drop_choice" != "y" && "$drop_choice" != "Y" ]]; then
        echo "$DB_NAME 데이터베이스가 존재합니다. 스크립트를 종료합니다."
        exit 1
    fi
    mysql -u "$DB_USER" -p"$DB_PASS" -e "DROP DATABASE $DB_NAME;" || { echo "$DB_NAME 데이터베이스 삭제 실패"; exit 1; }
fi

# --- 4. 데이터베이스 생성 ---
echo "$DB_NAME 데이터베이스 생성 중..."
mysql -u "$DB_USER" -p"$DB_PASS" -e "CREATE DATABASE $DB_NAME;" || { echo "$DB_NAME 데이터베이스 생성 실패"; exit 1; }

# --- 5. 1.sql 실행 (생성한 데이터베이스를 선택) ---
if [[ ! -f "$SQL_DIR/1.sql" ]]; then
    echo "Error: 1.sql 파일을 찾을 수 없습니다."
    exit 1
fi
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "$SQL_DIR/1.sql" || { echo "1.sql 실행 실패"; exit 1; }

# --- 6. parser.py 실행 (마지막 인자로 DB_NAME 추가) ---
if [[ ! -f "$SCRIPT_DIR/scripts/main.py" ]]; then
    echo "Error: main.py 파일을 찾을 수 없습니다."
    exit 1
fi
python3 "$SCRIPT_DIR/scripts/main.py" "$DB_USER" "$DB_PASS" "$DB_NAME" || { echo "main.py 실행 실패"; exit 1; }

# --- 7. 2.sql 실행 ---
if [[ ! -f "$SQL_DIR/2.sql" ]]; then
    echo "Error: 2.sql 파일을 찾을 수 없습니다."
    exit 1
fi
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "$SQL_DIR/2.sql" || { echo "2.sql 실행 실패"; exit 1; }

# --- 8. 3.sql 실행 ---
if [[ ! -f "$SQL_DIR/3.sql" ]]; then
    echo "Error: 3.sql 파일을 찾을 수 없습니다."
    exit 1
fi
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "$SQL_DIR/3.sql" || { echo "3.sql 실행 실패"; exit 1; }

# --- 9. 4.sql 실행 ---
if [[ ! -f "$SQL_DIR/4.sql" ]]; then
    echo "Error: 4.sql 파일을 찾을 수 없습니다."
    exit 1
fi
mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" < "$SQL_DIR/4.sql" || { echo "4.sql 실행 실패"; exit 1; }

echo "모든 단계가 성공적으로 완료되었습니다."
