"""ORIGINAL coursework version of the app, preserved for reference.

This is the app as originally built: a Tkinter GUI backed by Supabase via the
supabase-py client and a `run_query` RPC. The ONLY change is that the Supabase
URL/key are now read from environment variables instead of being hard-coded
(see ../../.env.example). Running it requires a Supabase project with this schema
and the run_query() function (sql/supabase_run_query.sql).

The top-level app/ (db.py, cli.py, gui.py) is the same functionality adapted to
run against a local PostgreSQL database with no cloud account required.
"""

import os
import tkinter as tk
from tkinter import messagebox, scrolledtext
from tkinter import ttk
from supabase import create_client, Client
import datetime

# Credentials are read from the environment — never hard-code them.
SUPABASE_URL = os.environ["SUPABASE_URL"]
SUPABASE_KEY = os.environ["SUPABASE_KEY"]

# Initialize Supabase client
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

# Validation functions
def validate_user_id(user_id: int) -> bool:
    """Check if a user ID exists in the User table."""
    response = supabase.table('User').select('userid').eq('userid', user_id).execute()
    return len(response.data) > 0

# CRUD Functions
def create_report(reporter_id: int, reported_id: int, reason: str, datetime_str: str, status: str = 'Pending') -> str:
    """Create: Insert a new report with validation."""
    try:
        if not (validate_user_id(reporter_id) and validate_user_id(reported_id)):
            return "Error: Invalid reporter or reported user ID."
        datetime.datetime.strptime(datetime_str, '%Y-%m-%d %H:%M:%S')
        if status not in ['Pending', 'Resolved']:
            return "Error: Status must be 'Pending' or 'Resolved'."
        data = {
            "reporteruserid": reporter_id,
            "reporteduserid": reported_id,
            "reason": reason,
            "datetime": datetime_str,
            "status": status
        }
        response = supabase.table('report').insert(data).execute()
        if hasattr(response, 'error') and response.error:
            return f"Error creating report: {response.error}"
        return f"Report created successfully: {response.data}"
    except ValueError:
        return "Error: Invalid datetime format (use YYYY-MM-DD HH:MM:SS)."
    except Exception as e:
        return f"Unexpected error: {e}"

def read_reports() -> str:
    """Read: Fetch all reports from the report table."""
    response = supabase.table('report').select("*").execute()
    if hasattr(response, 'error') and response.error:
        return f"Error reading reports: {response.error}"
    result = "Reports:\n"
    for report in response.data:
        result += f"{report}\n"
    return result

def update_report(report_id: int, new_reason: str) -> str:
    """Update: Modify a report's reason."""
    try:
        response = supabase.table('report').select('reportid').eq('reportid', report_id).execute()
        if not response.data:
            return "Error: Report ID does not exist."
        updates = {"reason": new_reason}
        response = supabase.table('report').update(updates).eq('reportid', report_id).execute()
        if hasattr(response, 'error') and response.error:
            return f"Error updating report: {response.error}"
        return f"Report updated successfully: {response.data}"
    except Exception as e:
        return f"Unexpected error: {e}"

def delete_report(report_id: int) -> str:
    """Delete: Remove a report by ID."""
    try:
        response = supabase.table('report').select('reportid').eq('reportid', report_id).execute()
        if not response.data:
            return "Error: Report ID does not exist."
        response = supabase.table('report').delete().eq('reportid', report_id).execute()
        if hasattr(response, 'error') and response.error:
            return f"Error deleting report: {response.error}"
        return "Report deleted successfully."
    except Exception as e:
        return f"Unexpected error: {e}"

# Complex Query Functions
def complex_query_1() -> str:
    """Set Operations: Users who have been reported or have reported others (UNION)."""
    response = supabase.rpc('run_query', {'query_text': """
        SELECT userid AS user_id FROM "User" WHERE userid IN (SELECT reporteruserid FROM report)
        UNION
        SELECT userid AS user_id FROM "User" WHERE userid IN (SELECT reporteduserid FROM report)
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 1 Results:\n{response.data}"

def complex_query_2() -> str:
    """Set Membership: Reports where the reporter has a Platinum subscription (IN)."""
    response = supabase.rpc('run_query', {'query_text': """
        SELECT * FROM report
        WHERE reporteruserid IN (SELECT userid FROM subscription WHERE tier = 'Platinum')
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 2 Results:\n{response.data}"

def complex_query_3() -> str:
    """Set Comparison: Users older than all reported users (ALL)."""
    response = supabase.rpc('run_query', {'query_text': """
        SELECT userid, name, age FROM "User"
        WHERE age > ALL (SELECT u.age FROM "User" u JOIN report r ON u.userid = r.reporteduserid)
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 3 Results:\n{response.data}"

def complex_query_4() -> str:
    """Subquery with WITH (CTE): Average age of users who have matches."""
    response = supabase.rpc('run_query', {'query_text': """
        WITH MatchedUsers AS (
            SELECT DISTINCT user1id AS userid FROM match
            UNION
            SELECT DISTINCT user2id AS userid FROM match
        )
        SELECT AVG(u.age) AS avg_age FROM "User" u JOIN MatchedUsers mu ON u.userid = mu.userid
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 4 Results:\n{response.data}"

def complex_query_5() -> str:
    """Advanced Aggregates with HAVING: Genders with more than 5 users."""
    response = supabase.rpc('run_query', {'query_text': """
        SELECT gender, COUNT(*) AS count
        FROM "User"
        GROUP BY gender
        HAVING COUNT(*) > 5
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 5 Results:\n{response.data}"

def complex_query_6() -> str:
    """OLAP Window Function: Rank users by number of swipes."""
    response = supabase.rpc('run_query', {'query_text': """
        SELECT swiperuserid, COUNT(*) AS swipe_count,
               RANK() OVER (ORDER BY COUNT(*) DESC) AS rank
        FROM swipe
        GROUP BY swiperuserid
    """}).execute()
    if hasattr(response, 'error') and response.error:
        return f"Error: {response.error}"
    return f"Query 6 Results:\n{response.data}"

# GUI Application
class TinderCRUDApp:
    def __init__(self, root):
        self.root = root
        root.title("Tinder Database Manager")
        root.geometry("600x400")

        # Menu Bar
        menubar = tk.Menu(root)
        filemenu = tk.Menu(menubar, tearoff=0)
        filemenu.add_command(label="Exit", command=root.quit)
        menubar.add_cascade(label="File", menu=filemenu)
        root.config(menu=menubar)

        # Tabs for CRUD and Queries
        self.tab_control = ttk.Notebook(root)
        self.crud_tab = ttk.Frame(self.tab_control)
        self.query_tab = ttk.Frame(self.tab_control)
        self.tab_control.add(self.crud_tab, text='CRUD Operations')
        self.tab_control.add(self.query_tab, text='Complex Queries')
        self.tab_control.pack(expand=1, fill="both")

        # CRUD Tab
        tk.Label(self.crud_tab, text="CRUD on Report Table").pack(pady=10)

        # Create Report
        self.create_frame = tk.Frame(self.crud_tab)
        self.create_frame.pack(pady=5)
        tk.Label(self.create_frame, text="Reporter ID:").grid(row=0, column=0)
        self.reporter_id = tk.Entry(self.create_frame)
        self.reporter_id.grid(row=0, column=1)
        tk.Label(self.create_frame, text="Reported ID:").grid(row=1, column=0)
        self.reported_id = tk.Entry(self.create_frame)
        self.reported_id.grid(row=1, column=1)
        tk.Label(self.create_frame, text="Reason:").grid(row=2, column=0)
        self.reason = tk.Entry(self.create_frame)
        self.reason.grid(row=2, column=1)
        tk.Label(self.create_frame, text="Datetime:").grid(row=3, column=0)
        self.datetime_entry = tk.Entry(self.create_frame)
        self.datetime_entry.grid(row=3, column=1)
        tk.Button(self.create_frame, text="Create", command=self.do_create).grid(row=4, column=1)

        # Read Reports
        tk.Button(self.crud_tab, text="Read Reports", command=self.do_read).pack(pady=5)

        # Update Report
        self.update_frame = tk.Frame(self.crud_tab)
        self.update_frame.pack(pady=5)
        tk.Label(self.update_frame, text="Report ID:").grid(row=0, column=0)
        self.update_id = tk.Entry(self.update_frame)
        self.update_id.grid(row=0, column=1)
        tk.Label(self.update_frame, text="New Reason:").grid(row=1, column=0)
        self.new_reason = tk.Entry(self.update_frame)
        self.new_reason.grid(row=1, column=1)
        tk.Button(self.update_frame, text="Update", command=self.do_update).grid(row=2, column=1)

        # Delete Report
        self.delete_frame = tk.Frame(self.crud_tab)
        self.delete_frame.pack(pady=5)
        tk.Label(self.delete_frame, text="Report ID:").grid(row=0, column=0)
        self.delete_id = tk.Entry(self.delete_frame)
        self.delete_id.grid(row=0, column=1)
        tk.Button(self.delete_frame, text="Delete", command=self.do_delete).grid(row=1, column=1)

        # Result Display
        self.result_text = scrolledtext.ScrolledText(self.crud_tab, height=10, width=70)
        self.result_text.pack(pady=10)

        # Query Tab
        tk.Label(self.query_tab, text="Complex SQL Queries").pack(pady=10)
        tk.Button(self.query_tab, text="Query 1: Set Operations (UNION)", command=self.run_query1).pack(pady=5)
        tk.Button(self.query_tab, text="Query 2: Set Membership (IN)", command=self.run_query2).pack(pady=5)
        tk.Button(self.query_tab, text="Query 3: Set Comparison (ALL)", command=self.run_query3).pack(pady=5)
        tk.Button(self.query_tab, text="Query 4: CTE with WITH", command=self.run_query4).pack(pady=5)
        tk.Button(self.query_tab, text="Query 5: Advanced Aggregates with HAVING", command=self.run_query5).pack(pady=5)
        tk.Button(self.query_tab, text="Query 6: OLAP Window Function (RANK)", command=self.run_query6).pack(pady=5)

        # Query Result Display
        self.query_result_text = scrolledtext.ScrolledText(self.query_tab, height=15, width=70)
        self.query_result_text.pack(pady=10)

    def do_create(self):
        reporter = int(self.reporter_id.get()) if self.reporter_id.get().isdigit() else None
        reported = int(self.reported_id.get()) if self.reported_id.get().isdigit() else None
        reason = self.reason.get()
        datetime_str = self.datetime_entry.get()
        result = create_report(reporter, reported, reason, datetime_str)
        self.result_text.insert(tk.END, result + "\n")

    def do_read(self):
        result = read_reports()
        self.result_text.insert(tk.END, result + "\n")

    def do_update(self):
        report_id = int(self.update_id.get()) if self.update_id.get().isdigit() else None
        new_reason = self.new_reason.get()
        result = update_report(report_id, new_reason)
        self.result_text.insert(tk.END, result + "\n")

    def do_delete(self):
        report_id = int(self.delete_id.get()) if self.delete_id.get().isdigit() else None
        result = delete_report(report_id)
        self.result_text.insert(tk.END, result + "\n")

    def run_query1(self):
        result = complex_query_1()
        self.query_result_text.insert(tk.END, result + "\n")

    def run_query2(self):
        result = complex_query_2()
        self.query_result_text.insert(tk.END, result + "\n")

    def run_query3(self):
        result = complex_query_3()
        self.query_result_text.insert(tk.END, result + "\n")

    def run_query4(self):
        result = complex_query_4()
        self.query_result_text.insert(tk.END, result + "\n")

    def run_query5(self):
        result = complex_query_5()
        self.query_result_text.insert(tk.END, result + "\n")

    def run_query6(self):
        result = complex_query_6()
        self.query_result_text.insert(tk.END, result + "\n")

# Run the GUI
if __name__ == "__main__":
    root = tk.Tk()
    app = TinderCRUDApp(root)
    root.mainloop()
