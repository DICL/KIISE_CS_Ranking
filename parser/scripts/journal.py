def parse_institution_txt(file_path):
    institutions = {}

    with open(file_path, mode='r', encoding='utf-8') as file:
        content = file.read()

    # Split content by two line breaks to get each record
    records = content.strip().split("\n\n")

    # Iterate through every 3-record set (serial number, abbreviation, institution name)
    for i in range(0, len(records), 3):
        if i + 2 < len(records):  # Ensure that we have all three fields for a complete record
            serial_number = records[i].strip()  # Serial number (not used)
            abbreviation = records[i + 1].strip()  # Abbreviation
            institution_name = records[i + 2].strip()  # Institution name

            # Add to dictionary: institution name as key and abbreviation as value
            institutions[institution_name] = abbreviation

    return institutions


