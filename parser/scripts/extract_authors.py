from lxml import etree
import os
import csv
import mysql.connector
import country as country

SAVE_TO_CSV = False
USE_CSRANKINGS_AUGMENTATION = True
BATCH_SIZE = 5000  # Larger batches = fewer round trips to MySQL


def load_country_codes(filepath):
    """Loads country codes from a CSV file into a dictionary."""
    country_code_map = {}
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            for row in csv.reader(f):
                if len(row) >= 2:
                    country_code_map[row[0].lower().strip()] = row[1].strip()
    except FileNotFoundError:
        print(f"Error: Country code file not found at {filepath}")
    return country_code_map


def get_country_code(affiliation, country_code_map):
    """Extracts the country name from an affiliation string and returns its code."""
    if not affiliation or affiliation == 'N/A':
        return None
    parts = affiliation.split(',')
    if parts:
        return country_code_map.get(parts[-1].strip().lower()) or None
    return None


def insert_authors_batch(cursor, batch):
    """Inserts a batch of (name, country) tuples. Returns row count."""
    if not batch:
        return 0
    sql = "INSERT INTO author (name, country) VALUES (%s, %s) ON DUPLICATE KEY UPDATE country=VALUES(country)"
    cursor.executemany(sql, batch)
    return cursor.rowcount


def run(conn):
    script_dir = os.path.dirname(os.path.abspath(__file__))
    parent_dir = os.path.dirname(script_dir)
    parent_parent_dir = os.path.dirname(parent_dir)
    xml_file_path = os.path.join(parent_parent_dir, 'dblp.xml')
    files_dir = os.path.join(parent_dir, 'files')

    if not os.path.exists(xml_file_path):
        print(f"Error: dblp.xml not found at {xml_file_path}")
        return

    # --- Load all lookup tables up front (small files, fast) ---
    country_code_map = load_country_codes(os.path.join(files_dir, 'country_code.csv'))
    if not country_code_map:
        print("Country code map could not be loaded. Aborting.")
        return

    univ_to_country = {}
    author_to_univ = {}
    if USE_CSRANKINGS_AUGMENTATION:
        univ_to_country = country.parse_univ_country(os.path.join(files_dir, 'country.csv'))
        author_to_univ = country.parse_authtor_univ(os.path.join(files_dir, 'csrankings.csv'))

    # --- Single-pass XML parse ---
    # Collect affiliation map from <www>, then resolve countries for publication authors
    # in one pass so we never hold the full XML tree in memory.
    pub_tags = {"article", "inproceedings"}

    author_affiliation_map = {}   # name -> affiliation string (from <www>)
    publication_authors = set()   # names seen in publications

    print("Parsing XML (single pass)...")
    context = etree.iterparse(
        xml_file_path,
        events=('end',),
        tag=list(pub_tags) + ['www'],
        dtd_validation=True,
        load_dtd=True,
    )

    for _, elem in context:
        tag = elem.tag
        if tag == 'www':
            note = elem.find('note[@type="affiliation"]')
            if note is not None and note.text:
                author_elem = elem.find('author')
                if author_elem is not None and author_elem.text:
                    author_affiliation_map[author_elem.text] = note.text
        elif tag in pub_tags:
            for a in elem.findall('author'):
                if a.text:
                    publication_authors.add(a.text)

        elem.clear()
        while elem.getprevious() is not None:
            del elem.getparent()[0]

    print(f"XML parsed. {len(publication_authors)} unique pub authors, "
          f"{len(author_affiliation_map)} affiliations found.")

    # --- Resolve country codes and stream directly into DB ---
    cursor = conn.cursor()
    conn.autocommit = False

    batch = []
    total_inserted = 0
    found_country = 0

    for author in publication_authors:
        affiliation = author_affiliation_map.get(author)
        code = get_country_code(affiliation, country_code_map) if affiliation else None

        if code is None and USE_CSRANKINGS_AUGMENTATION:
            univ = author_to_univ.get(author)
            if univ:
                code = univ_to_country.get(univ)

        if code is None:
            continue  # Skip authors with no country — don't store NULL rows

        found_country += 1
        batch.append((author, code))

        if len(batch) >= BATCH_SIZE:
            try:
                total_inserted += insert_authors_batch(cursor, batch)
                conn.commit()
            except mysql.connector.Error as err:
                print(f"DB error: {err}")
                conn.rollback()
            batch.clear()

    # Flush remainder
    if batch:
        try:
            total_inserted += insert_authors_batch(cursor, batch)
            conn.commit()
        except mysql.connector.Error as err:
            print(f"DB error on final batch: {err}")
            conn.rollback()

    cursor.close()
    print(f"Resolved country for {found_country}/{len(publication_authors)} authors.")
    print(f"Total DB rows inserted/updated: {total_inserted}")

    # --- Optional CSV export ---
    if SAVE_TO_CSV:
        # Re-resolve for sorted output (cheap — just dicts, no XML re-parse)
        rows = []
        for author in publication_authors:
            affiliation = author_affiliation_map.get(author)
            code = get_country_code(affiliation, country_code_map) if affiliation else None
            if code is None and USE_CSRANKINGS_AUGMENTATION:
                univ = author_to_univ.get(author)
                if univ:
                    code = univ_to_country.get(univ)
            if code:
                rows.append((author, code))

        output_file = os.path.join(files_dir, 'author_country_codes.csv')
        with open(output_file, 'w', encoding='utf-8', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(["author", "country_code"])
            writer.writerows(sorted(rows))
        print(f"Saved to {output_file}")


if __name__ == "__main__":
    pass

