from lxml import etree
import mysql.connector
import os
from csrankings import areadict

# booktitle/journal -> (area_key, conference_acronym)
# areadict: {Area("cikm"): [Conference("CIKM"), ...], ...}
# Area key는 소문자 문자열, Conference는 DBLP booktitle 문자열
confdict = {}   # dblp booktitle -> area_key  (기존 용도 유지)
acrodict = {}   # dblp booktitle -> conference acronym (NEW: 대소문자 정규화된 acronym)

for area_key, conf_list in areadict.items():
    # area_key 자체가 대부분 conference acronym의 소문자 버전
    # (예: "cikm" -> "CIKM", "neurips/nips" -> "NeurIPS/NIPS")
    # conference 테이블의 acronym 컬럼 값과 매핑하기 위해 area_key를 그대로 사용.
    # 4.sql INSERT INTO publication ... JOIN conference c ON LOWER(p.area) = LOWER(c.acronym)
    # 이 조인이 동작하려면 all_publication.area 에 area_key를 넣으면 됨 (기존 동작 유지).
    # 추가로 all_publication.conference_acronym 컬럼에는 실제 acronym 문자열을 저장.
    for conf_name in conf_list:
        confdict[conf_name] = area_key
        acrodict[conf_name] = str(area_key)  # area_key를 acronym으로 사용

all_elements = {
    "article", "inproceedings", "proceedings", "book", "incollection",
    "phdthesis", "mastersthesis", "www",
}

def insert_into_db(conn, data):
    """
    data: list of [title, first_author, year, area, conference_acronym]
    all_publication 컬럼: title, author, year, area, conference_acronym
    """
    cursor = conn.cursor()
    sql = """
    INSERT INTO all_publication (title, author, year, area, conference_acronym)
    VALUES (%s, %s, %s, %s, %s)
    """
    try:
        cursor.execute("SET FOREIGN_KEY_CHECKS=0;")
        conn.start_transaction()
        cursor.executemany(sql, data)
        conn.commit()
        cursor.execute("SET FOREIGN_KEY_CHECKS=1;")
        return cursor.rowcount
    except mysql.connector.Error as err:
        print(f"Error: {err}")
        conn.rollback()
        return 0
    finally:
        cursor.close()


def parse_xml_stream(file_path, conn):
    batch_data   = []
    batch_size   = 1000
    total_inserted = 0

    TARGET_PUB = {'article', 'inproceedings'}

    # 현재 파싱 중인 publication 상태
    data = None          # dict | None
    area = None          # area_key
    conf_acronym = None  # conference acronym
    first_author_captured = False

    for event, elem in etree.iterparse(
        file_path,
        events=('start', 'end'),
        encoding='utf-8',
        dtd_validation=True,
        load_dtd=True,
    ):
        if event == 'start':
            if elem.tag in TARGET_PUB:
                data = {}
                area = None
                conf_acronym = None
                first_author_captured = False

        elif event == 'end':
            if data is not None:
                if elem.tag == 'author':
                    # 1저자만 기록 (첫 번째 <author> 태그)
                    if not first_author_captured and elem.text:
                        data['author'] = elem.text
                        first_author_captured = True

                elif elem.tag in ('booktitle', 'journal'):
                    venue = elem.text
                    if venue and venue in confdict:
                        area         = confdict[venue]
                        conf_acronym = acrodict[venue]

                elif elem.tag == 'pages':
                    pages_text = elem.text
                    if pages_text and '-' in pages_text:
                        try:
                            start, end = map(int, pages_text.split('-'))
                            data['short_page'] = (end - start) <= 4
                        except ValueError:
                            data['short_page'] = False
                    else:
                        data['short_page'] = False

                elif elem.tag == 'year':
                    data['year'] = elem.text

                elif elem.tag == 'title':
                    data['title'] = elem.text

                elif elem.tag in TARGET_PUB:
                    # publication 종료: 조건 확인 후 배치에 추가
                    if area and 'year' in data and data['year'] is not None:
                        try:
                            year_int = int(data['year'])
                            if not data.get('short_page', False) and year_int >= 2014:
                                batch_data.append([
                                    data.get('title'),
                                    data.get('author'),
                                    data['year'],
                                    area,
                                    conf_acronym,
                                ])
                        except (ValueError, TypeError):
                            pass
                    data = None

            if elem.tag in all_elements:
                elem.clear()
                while elem.getprevious() is not None:
                    del elem.getparent()[0]

            if len(batch_data) >= batch_size:
                inserted_count  = insert_into_db(conn, batch_data)
                total_inserted += inserted_count
                print(f"Processed {total_inserted} publications...")
                batch_data = []

    if batch_data:
        inserted_count  = insert_into_db(conn, batch_data)
        total_inserted += inserted_count

    print(f"Total publications inserted: {total_inserted}")


def run(conn):
    script_dir        = os.path.dirname(os.path.abspath(__file__))
    parent_dir        = os.path.dirname(script_dir)
    parent_parent_dir = os.path.dirname(parent_dir)

    xml_file_path = os.path.join(parent_parent_dir, 'dblp.xml')
    parse_xml_stream(xml_file_path, conn)
