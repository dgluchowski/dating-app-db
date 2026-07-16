"""Database access layer for the dating-app CRUD + query tool.

Connects to a local (or any) PostgreSQL instance using credentials read from
the environment, so nothing sensitive is hard-coded. Configure via a `.env`
file (see `.env.example`) or real environment variables:

    DATABASE_URL=postgresql://user:password@localhost:5432/dating_app

CRUD operations use parameterized SQL (values passed separately from the query
text) so user input can never alter the query structure. The six analytical
queries reuse the exact SQL from the coursework and are read-only.

Every operation opens a connection, runs inside a transaction, and closes the
connection (via contextlib.closing) so connections are not leaked.
"""

from __future__ import annotations

import datetime
import os
from contextlib import closing

import psycopg2
import psycopg2.extras

try:
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:  # python-dotenv is optional; real env vars work too
    pass


def get_connection():
    """Open a new connection using DATABASE_URL (or standard PG* env vars)."""
    dsn = os.getenv("DATABASE_URL")
    if dsn:
        return psycopg2.connect(dsn)
    # Fall back to individual PG* variables if DATABASE_URL isn't set.
    return psycopg2.connect(
        host=os.getenv("PGHOST", "localhost"),
        port=os.getenv("PGPORT", "5432"),
        dbname=os.getenv("PGDATABASE", "dating_app"),
        user=os.getenv("PGUSER", "postgres"),
        password=os.getenv("PGPASSWORD", ""),
    )


def _fetch_all(sql: str, params=None):
    """Run a read-only query and return a list of dict rows."""
    with closing(get_connection()) as conn, conn, conn.cursor(
        cursor_factory=psycopg2.extras.RealDictCursor
    ) as cur:
        cur.execute(sql, params)
        return [dict(r) for r in cur.fetchall()]


# ---------- validation ----------
def user_exists(user_id: int) -> bool:
    """Return True if a user with this id exists."""
    return bool(_fetch_all('SELECT 1 FROM "User" WHERE userid = %s', (user_id,)))


# ---------- CRUD on the report table ----------
def create_report(reporter_id, reported_id, reason, datetime_str, status="Pending") -> str:
    """Insert a new report after validating its inputs."""
    try:
        if reporter_id is None or reported_id is None:
            return "Error: Reporter and reported IDs must be integers."
        if not (user_exists(reporter_id) and user_exists(reported_id)):
            return "Error: Invalid reporter or reported user ID."
        datetime.datetime.strptime(datetime_str, "%Y-%m-%d %H:%M:%S")
        if status not in ("Pending", "Resolved"):
            return "Error: Status must be 'Pending' or 'Resolved'."
        with closing(get_connection()) as conn, conn, conn.cursor() as cur:
            cur.execute(
                """INSERT INTO report
                   (reporteruserid, reporteduserid, reason, datetime, status)
                   VALUES (%s, %s, %s, %s, %s) RETURNING reportid""",
                (reporter_id, reported_id, reason, datetime_str, status),
            )
            new_id = cur.fetchone()[0]
        return f"Report created successfully (reportid={new_id})."
    except ValueError:
        return "Error: Invalid datetime format (use YYYY-MM-DD HH:MM:SS)."
    except psycopg2.Error as e:
        return f"Database error: {e.pgerror or e}"


def read_reports() -> str:
    """Return all reports as a readable string."""
    try:
        rows = _fetch_all("SELECT * FROM report ORDER BY reportid")
        if not rows:
            return "No reports found."
        return "Reports:\n" + "\n".join(str(r) for r in rows)
    except psycopg2.Error as e:
        return f"Database error: {e.pgerror or e}"


def update_report(report_id, new_reason) -> str:
    """Update a report's reason."""
    try:
        with closing(get_connection()) as conn, conn, conn.cursor() as cur:
            cur.execute("SELECT 1 FROM report WHERE reportid = %s", (report_id,))
            if cur.fetchone() is None:
                return "Error: Report ID does not exist."
            cur.execute(
                "UPDATE report SET reason = %s WHERE reportid = %s",
                (new_reason, report_id),
            )
        return f"Report {report_id} updated successfully."
    except psycopg2.Error as e:
        return f"Database error: {e.pgerror or e}"


def delete_report(report_id) -> str:
    """Delete a report by id."""
    try:
        with closing(get_connection()) as conn, conn, conn.cursor() as cur:
            cur.execute("SELECT 1 FROM report WHERE reportid = %s", (report_id,))
            if cur.fetchone() is None:
                return "Error: Report ID does not exist."
            cur.execute("DELETE FROM report WHERE reportid = %s", (report_id,))
        return f"Report {report_id} deleted successfully."
    except psycopg2.Error as e:
        return f"Database error: {e.pgerror or e}"


# ---------- Six analytical queries (read-only; SQL preserved from coursework) ----------
COMPLEX_QUERIES = {
    "1. Set Operations (UNION): users who reported or were reported": """
        SELECT userid AS user_id FROM "User" WHERE userid IN (SELECT reporteruserid FROM report)
        UNION
        SELECT userid AS user_id FROM "User" WHERE userid IN (SELECT reporteduserid FROM report)
    """,
    "2. Set Membership (IN): reports by Platinum subscribers": """
        SELECT * FROM report
        WHERE reporteruserid IN (SELECT userid FROM subscription WHERE tier = 'Platinum')
    """,
    "3. Set Comparison (ALL): users older than all reported users": """
        SELECT userid, name, age FROM "User"
        WHERE age > ALL (SELECT u.age FROM "User" u JOIN report r ON u.userid = r.reporteduserid)
    """,
    "4. CTE (WITH): average age of matched users": """
        WITH MatchedUsers AS (
            SELECT DISTINCT user1id AS userid FROM match
            UNION
            SELECT DISTINCT user2id AS userid FROM match
        )
        SELECT AVG(u.age) AS avg_age FROM "User" u JOIN MatchedUsers mu ON u.userid = mu.userid
    """,
    "5. Aggregates + HAVING: genders with more than 5 users": """
        SELECT gender, COUNT(*) AS count
        FROM "User"
        GROUP BY gender
        HAVING COUNT(*) > 5
    """,
    "6. Window function (RANK): users ranked by swipe count": """
        SELECT swiperuserid, COUNT(*) AS swipe_count,
               RANK() OVER (ORDER BY COUNT(*) DESC) AS rank
        FROM swipe
        GROUP BY swiperuserid
    """,
}


def run_complex_query(sql: str) -> str:
    """Execute one of the read-only analytical queries and format the rows."""
    try:
        rows = _fetch_all(sql)
        if not rows:
            return "(no rows)"
        return "\n".join(str(r) for r in rows)
    except psycopg2.Error as e:
        return f"Database error: {e.pgerror or e}"
