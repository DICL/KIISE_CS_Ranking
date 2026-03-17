import sys
import mysql.connector
import extract_authors
import extract_publications

def main():
    if len(sys.argv) != 4:
        print("Usage: python main.py <username> <password> <database>")
        sys.exit(1)

    mysql_username = sys.argv[1]
    mysql_password = sys.argv[2]
    mysql_database = sys.argv[3]

    db_config = {
        'host': 'localhost',
        'user': mysql_username,
        'password': mysql_password,
        'database': mysql_database,
        'port': '3306'
    }

    try:
        conn = mysql.connector.connect(**db_config)
        print("Database connection successful.")
    except mysql.connector.Error as err:
        print(f"Database connection error: {err}")
        sys.exit(1)

    print("Starting author extraction...")
    extract_authors.run(conn)
    print("Author extraction finished.")

    print("Starting publication parsing...")
    extract_publications.run(conn)
    print("Publication parsing finished.")

    conn.close()
    print("Database connection closed.")

if __name__ == "__main__":
    main()
