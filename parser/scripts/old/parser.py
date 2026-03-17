from lxml import etree
import mysql.connector
import os
import country 
import csrankings 
import sys

# 인자의 개수 확인: 스크립트 이름, 사용자 이름, 비밀번호 => 총 3개가 필요합니다.
if len(sys.argv) != 4:
    print("사용법: python script.py <username> <password> <database>")
    sys.exit(1)

mysql_username = sys.argv[1]
mysql_password = sys.argv[2]
mysql_database = sys.argv[3]

# all of the element types in dblp
all_elements = {"article", "inproceedings", "proceedings", "book", "incollection", "phdthesis", "mastersthesis", "www"}
# all of the feature types in dblp
all_features = {"address", "author", "booktitle", "cdrom", "chapter", "cite", "crossref", "editor", "ee", "isbn",
                "journal", "month", "note", "number", "pages", "publisher", "school", "series", "title", "url",
                "volume", "year"}
filtered_features = ["title", "author", "year", "country", "area"]

# MySQL 데이터베이스 연결 설정
db_config = {
    'host': 'localhost',
    'user': mysql_username,
    'password': mysql_password,
    'database': mysql_database,
    'port': '3306'
}
'''CREATE TABLE IF NOT EXISTS publications (id INT AUTO_INCREMENT PRIMARY KEY, 
    type VARCHAR(30),
    author VARCHAR(255), 
    booktitle VARCHAR(255),
    cite VARCHAR(255),
    crossref VARCHAR(255),
    ee VARCHAR(255),
    isbn VARCHAR(255),
    journal VARCHAR(255),
    school VARCHAR(255),
    title Text,
    url VARCHAR(255),
    country VARCHAR(40),
    year INT);
'''


    
def insert_into_db(conn, data):
    cursor = conn.cursor()
    # print(data)
    sql = """
    INSERT INTO all_publication (title, author, year, country, area)
    VALUES (%s, %s, %s, %s, %s)
    """
    try:
        conn.start_transaction()
        cursor.executemany(sql, data)
        conn.commit()
    except mysql.connector.Error as err:
        print(f"Error: {err}")
    finally:
        cursor.close()

def dict_to_field_values(data):
    tmp = []
    for feat in filtered_features:
        if feat in data:
            tmp.append(data[feat])
        else:
            tmp.append(None)
    return tmp
def parse_xml_stream(file_path, conn):
    batch_data = []
    batch_size = 1000

    data = dict()
    area = None
    # `iterparse`를 사용하여 XML 파일을 스트리밍 방식으로 읽기
    for event, elem in etree.iterparse(file_path, events=('end','start'), encoding='utf-8', dtd_validation=True):
        if event == 'start' and elem.tag in ['article', 'inproceedings']:
            data = dict()
            
        # elif event == 'start' and elem.tag in filtered_features:
        elif event == 'start':
            if elem.tag == 'author':
                author = elem.text
                data['author'] = author
                ct = None
                if author in author_to_univ:
                    univ = author_to_univ[author]
                    if univ in univ_to_country:
                        ct = univ_to_country[univ]
                    else:
                        ct = 'us'
                else:
                    ct = 'unknown'
                data['country'] = ct
            elif elem.tag in ['booktitle', 'journal']:
                confname = elem.text    
                # print(elem.tag, confname)
                # if area != None:
                #     continue
                # if elem.tag == 'booktitle' and confname in csrankings.confdict:
                #     area = csrankings.confdict[confname]
                # elif elem.tag == 'journal':
                #     area = confname
                if confname in csrankings.confdict: area =  csrankings.confdict[confname]
                # data['booktitle'] = elem.text

            elif elem.tag == 'year':
                data['year'] = elem.text
            elif elem.tag == 'title':
                data['title'] = elem.text
        elif event == 'end' and elem.tag in all_elements:
            elem.clear()
            if area:
                data['area'] = area
            
            if 'year' in data:
                if data['year'] is not None and int(data['year']) >= 2014 and 'area' in data:
                    batch_data.append(dict_to_field_values(data))
                    # print(data)
            area = None
            if len(batch_data) >= batch_size:
                insert_into_db(conn, batch_data)
                batch_data = []
        else:
            continue
    if batch_data:
        insert_into_db(conn, batch_data)

if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    parent_dir = os.path.dirname(script_dir)
    parent_parent_dir = os.path.dirname(parent_dir)
    univ_to_country = country.parse_univ_country(os.path.join(parent_dir, 'files', 'country.csv'))
    author_to_univ = country.parse_authtor_univ(os.path.join(parent_dir, 'files', 'csrankings.csv'))

    xml_file_path = os.path.join(parent_parent_dir, 'dblp.xml')

    try:
        conn = mysql.connector.connect(**db_config)
    except mysql.connector.Error as err:
        print(f"연결 오류: {err}")
    
    parse_xml_stream(xml_file_path, conn)

    conn.close()
