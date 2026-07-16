"""Command-line interface for the dating-app database.

A menu-driven CLI for CRUD operations on the report table plus the six
analytical queries. Runs headless (no display needed).

    python app/cli.py
"""

from __future__ import annotations

import db


def _menu() -> None:
    print(
        "\n=== Dating-App Database Manager (CLI) ===\n"
        "1. Create report\n"
        "2. Read reports\n"
        "3. Update report reason\n"
        "4. Delete report\n"
        "5. Run an analytical query\n"
        "0. Exit"
    )


def _run_query_menu() -> None:
    keys = list(db.COMPLEX_QUERIES)
    for i, k in enumerate(keys, 1):
        print(f"  {i}. {k}")
    choice = input("Query #: ").strip()
    if choice.isdigit() and 1 <= int(choice) <= len(keys):
        print(db.run_complex_query(db.COMPLEX_QUERIES[keys[int(choice) - 1]]))
    else:
        print("Invalid choice.")


def main() -> None:
    while True:
        _menu()
        choice = input("Choose an option: ").strip()
        if choice == "1":
            reporter = input("Reporter ID: ").strip()
            reported = input("Reported ID: ").strip()
            reason = input("Reason: ").strip()
            dt = input("Datetime (YYYY-MM-DD HH:MM:SS): ").strip()
            print(db.create_report(
                int(reporter) if reporter.isdigit() else None,
                int(reported) if reported.isdigit() else None,
                reason, dt,
            ))
        elif choice == "2":
            print(db.read_reports())
        elif choice == "3":
            rid = input("Report ID: ").strip()
            print(db.update_report(int(rid) if rid.isdigit() else None,
                                   input("New reason: ").strip()))
        elif choice == "4":
            rid = input("Report ID: ").strip()
            print(db.delete_report(int(rid) if rid.isdigit() else None))
        elif choice == "5":
            _run_query_menu()
        elif choice == "0":
            print("Goodbye.")
            break
        else:
            print("Invalid option.")


if __name__ == "__main__":
    main()
