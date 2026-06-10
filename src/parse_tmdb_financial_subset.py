from __future__ import annotations

import argparse
import csv
import hashlib
import re
from pathlib import Path


DEFAULT_INPUT = Path(__file__).resolve().parents[1] / "data" / "Tmdb_11k.csv"
DEFAULT_OUTPUT = Path(__file__).resolve().parents[1] / "data" / "parsed_tmdb_11k_financial_raw"
REQUIRED_COLUMNS = {
    "id",
    "title",
    "release_year",
    "runtime",
    "original_language",
    "genre",
    "director",
    "main_production_company",
    "top_cast",
    "average_rating",
    "num_votes",
    "budget",
    "revenue",
    "popularity",
    "overview",
}


def clean_text(value):
    if value is None:
        return None

    text = str(value).strip()
    if text == "" or text.lower() in {"nan", "none", "null"}:
        return None

    try:
        repaired = text.encode("latin1").decode("utf-8")
        if repaired and repaired != text:
            return repaired
    except Exception:
        pass

    return text


def split_list_text(value):
    text = clean_text(value)
    if not text:
        return []
    return [item.strip() for item in text.split(",") if item.strip()]


def safe_int(value):
    try:
        text = clean_text(value)
        if text is None:
            return None
        return int(float(text))
    except Exception:
        return None


def safe_float(value):
    try:
        text = clean_text(value)
        if text is None:
            return None
        return float(text)
    except Exception:
        return None


def stable_text_id(prefix, value):
    text = clean_text(value)
    if not text:
        return None

    normalized = re.sub(r"\s+", " ", text.lower()).strip()
    digest = hashlib.md5(normalized.encode("utf-8")).hexdigest()[:12]
    slug = re.sub(r"[^a-z0-9]+", "_", normalized).strip("_")[:40]
    return f"{prefix}_{slug}_{digest}" if slug else f"{prefix}_{digest}"


def open_writer(path, fieldnames):
    handle = path.open("w", newline="", encoding="utf-8")
    writer = csv.DictWriter(handle, fieldnames=fieldnames)
    writer.writeheader()
    return handle, writer


def write_report(report_path, counters):
    with report_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=["metric", "value"])
        writer.writeheader()
        for key, value in counters.items():
            writer.writerow({"metric": key, "value": value})


def parse_financial_subset(input_path, output_dir, limit=None):
    output_dir.mkdir(parents=True, exist_ok=True)

    paths = {
        "movies": output_dir / "raw_movies.csv",
        "genres": output_dir / "raw_movie_genres.csv",
        "companies": output_dir / "raw_movie_companies.csv",
        "directors": output_dir / "raw_movie_directors.csv",
        "cast": output_dir / "raw_movie_cast.csv",
        "crew": output_dir / "raw_movie_crew.csv",
        "source_subset": output_dir / "tmdb_financial_movies.csv",
        "report": output_dir / "parse_report.csv",
    }

    movie_fields = [
        "movie_id",
        "tmdb_id",
        "title",
        "release_year",
        "runtime",
        "original_language",
        "average_rating",
        "num_votes",
        "budget",
        "revenue",
        "popularity",
        "overview",
    ]
    writer_specs = {
        "movies": movie_fields,
        "genres": ["movie_id", "genre_id", "genre_name", "genre_order"],
        "companies": ["movie_id", "company_id", "company_name", "company_order", "company_role"],
        "directors": ["movie_id", "person_id", "person_name", "director_order"],
        "cast": ["movie_id", "person_id", "person_name", "known_for_department", "character", "cast_order"],
        "crew": ["movie_id", "person_id", "person_name", "department", "job"],
    }

    handles = []
    writers = {}
    for name, fieldnames in writer_specs.items():
        handle, writer = open_writer(paths[name], fieldnames)
        handles.append(handle)
        writers[name] = writer

    counters = {
        "input_rows": 0,
        "skipped_missing_movie_id": 0,
        "skipped_incomplete_financials": 0,
        "movie_rows": 0,
        "genre_rows": 0,
        "company_rows": 0,
        "director_rows": 0,
        "cast_rows": 0,
        "crew_rows": 0,
    }

    try:
        with input_path.open(newline="", encoding="utf-8-sig") as input_handle, paths["source_subset"].open(
            "w", newline="", encoding="utf-8"
        ) as subset_handle:
            reader = csv.DictReader(input_handle)
            missing_columns = sorted(REQUIRED_COLUMNS - set(reader.fieldnames or []))
            if missing_columns:
                raise ValueError(f"Input CSV is missing required columns: {', '.join(missing_columns)}")

            subset_writer = csv.DictWriter(subset_handle, fieldnames=reader.fieldnames)
            subset_writer.writeheader()

            for row in reader:
                counters["input_rows"] += 1

                movie_id_int = safe_int(row.get("id"))
                if movie_id_int is None:
                    counters["skipped_missing_movie_id"] += 1
                    continue

                budget = safe_int(row.get("budget"))
                revenue = safe_int(row.get("revenue"))
                if budget is None or revenue is None or budget <= 0 or revenue <= 0:
                    counters["skipped_incomplete_financials"] += 1
                    continue

                movie_id = str(movie_id_int)
                subset_writer.writerow(row)

                writers["movies"].writerow(
                    {
                        "movie_id": movie_id,
                        "tmdb_id": movie_id_int,
                        "title": clean_text(row.get("title")),
                        "release_year": safe_int(row.get("release_year")),
                        "runtime": safe_int(row.get("runtime")),
                        "original_language": clean_text(row.get("original_language")),
                        "average_rating": safe_float(row.get("average_rating")),
                        "num_votes": safe_int(row.get("num_votes")),
                        "budget": budget,
                        "revenue": revenue,
                        "popularity": safe_float(row.get("popularity")),
                        "overview": clean_text(row.get("overview")),
                    }
                )
                counters["movie_rows"] += 1

                for genre_order, genre_name in enumerate(split_list_text(row.get("genre"))):
                    writers["genres"].writerow(
                        {
                            "movie_id": movie_id,
                            "genre_id": stable_text_id("genre", genre_name),
                            "genre_name": genre_name,
                            "genre_order": genre_order,
                        }
                    )
                    counters["genre_rows"] += 1

                company_name = clean_text(row.get("main_production_company"))
                if company_name:
                    writers["companies"].writerow(
                        {
                            "movie_id": movie_id,
                            "company_id": stable_text_id("company", company_name),
                            "company_name": company_name,
                            "company_order": 0,
                            "company_role": "main_production_company",
                        }
                    )
                    counters["company_rows"] += 1

                for director_order, director_name in enumerate(split_list_text(row.get("director"))):
                    person_id = stable_text_id("person", director_name)
                    writers["directors"].writerow(
                        {
                            "movie_id": movie_id,
                            "person_id": person_id,
                            "person_name": director_name,
                            "director_order": director_order,
                        }
                    )
                    counters["director_rows"] += 1

                    writers["crew"].writerow(
                        {
                            "movie_id": movie_id,
                            "person_id": person_id,
                            "person_name": director_name,
                            "department": "Directing",
                            "job": "Director",
                        }
                    )
                    counters["crew_rows"] += 1

                for cast_order, cast_name in enumerate(split_list_text(row.get("top_cast"))):
                    writers["cast"].writerow(
                        {
                            "movie_id": movie_id,
                            "person_id": stable_text_id("person", cast_name),
                            "person_name": cast_name,
                            "known_for_department": "Acting",
                            "character": None,
                            "cast_order": cast_order,
                        }
                    )
                    counters["cast_rows"] += 1

                if limit is not None and counters["movie_rows"] >= limit:
                    break
    finally:
        for handle in handles:
            handle.close()

    write_report(paths["report"], counters)
    return paths, counters


def main():
    parser = argparse.ArgumentParser(
        description="Parse the TMDb 11k financial CSV into normalized raw tables for the dbt BigQuery pipeline."
    )
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT)
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--limit", type=int, default=None, help="Optional max number of financial movies to write.")
    args = parser.parse_args()

    paths, counters = parse_financial_subset(args.input, args.output_dir, args.limit)

    print("=" * 60)
    print("DONE")
    print(f"Input: {args.input}")
    print(f"Output directory: {args.output_dir}")
    print("-" * 60)
    for key, value in counters.items():
        print(f"{key}: {value:,}")
    print("-" * 60)
    for name, path in paths.items():
        print(f"{name}: {path}")


if __name__ == "__main__":
    main()
