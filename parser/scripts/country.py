import csv

def parse_univ_country(file_path):
    univ_to_country = {}
    with open(file_path, mode='r', newline='', encoding='utf-8') as file:
        reader = csv.DictReader(file)
        for row in reader:
            institution = row['institution']
            countryabbrv = row['countryabbrv']
            univ_to_country[institution] = countryabbrv
    return univ_to_country

def parse_authtor_univ(file_path):
    author_to_univ = {}
    with open(file_path, mode='r', newline='', encoding='utf-8') as file:
        reader = csv.DictReader(file)
        for row in reader:
            name = row['name']
            aff = row['affiliation']
            author_to_univ[name] = aff
    return author_to_univ

