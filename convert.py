import csv
import os

def convert_movies(src_dir):
    src_file = os.path.join(src_dir, 'movies.dat')
    dest_file = os.path.join(src_dir, 'movies.csv')
    print(f"Converting {src_file} -> {dest_file}")
    with open(src_file, 'r', encoding='latin-1') as f_in, \
         open(dest_file, 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['movieId', 'title', 'genres'])
        for line in f_in:
            parts = line.strip().split('::')
            if len(parts) >= 3:
                writer.writerow(parts[:3])
            else:
                print(f"Skipping malformed movie line: {line}")

def convert_ratings(src_dir):
    src_file = os.path.join(src_dir, 'ratings.dat')
    dest_file = os.path.join(src_dir, 'ratings.csv')
    print(f"Converting {src_file} -> {dest_file}")
    with open(src_file, 'r', encoding='latin-1') as f_in, \
         open(dest_file, 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['userId', 'movieId', 'rating', 'timestamp'])
        for line in f_in:
            parts = line.strip().split('::')
            if len(parts) >= 4:
                writer.writerow(parts[:4])
            else:
                print(f"Skipping malformed rating line: {line}")

def convert_users(src_dir):
    src_file = os.path.join(src_dir, 'users.dat')
    dest_file = os.path.join(src_dir, 'users.csv')
    print(f"Converting {src_file} -> {dest_file}")
    with open(src_file, 'r', encoding='latin-1') as f_in, \
         open(dest_file, 'w', newline='', encoding='utf-8') as f_out:
        writer = csv.writer(f_out)
        writer.writerow(['userId', 'gender', 'age', 'occupation'])
        for line in f_in:
            parts = line.strip().split('::')
            if len(parts) >= 4:
                writer.writerow(parts[:4])
            else:
                print(f"Skipping malformed user line: {line}")

if __name__ == '__main__':
    script_dir = os.path.dirname(os.path.abspath(__file__))
    import_dir = os.path.join(script_dir, 'import')
    convert_movies(import_dir)
    convert_ratings(import_dir)
    convert_users(import_dir)
    print("Conversion completed successfully.")
