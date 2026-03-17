import csv
import os
from collections import Counter

def find_duplicate_authors(file_path):
    """
    Reads a CSV file and finds duplicate authors.
    """
    if not os.path.exists(file_path):
        print(f"Error: File not found at {file_path}")
        return

    authors = []
    with open(file_path, 'r', encoding='utf-8') as f:
        reader = csv.reader(f)
        # Skip header
        next(reader, None)
        for row in reader:
            if row:
                authors.append(row[0])

    # Count occurrences of each author
    author_counts = Counter(authors)

    # Find duplicates
    duplicates = {author: count for author, count in author_counts.items() if count > 1}

    print(f"Total unique authors found: {len(author_counts)}")
    if duplicates:
        print(f"Found {len(duplicates)} duplicate authors:")
        for author, count in duplicates.items():
            print(f"  - {author} (appears {count} times)")
    else:
        print("No duplicate authors found.")

if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    parent_dir = os.path.dirname(script_dir)
    input_csv = os.path.join(parent_dir, 'files', 'author_affiliations_from_www.csv')
    
    find_duplicate_authors(input_csv)
