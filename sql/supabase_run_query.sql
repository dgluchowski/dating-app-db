-- ============================================================
--  OPTIONAL — only needed for the original Supabase version of the
--  app (app/original_supabase/). The local-Postgres app does NOT
--  use this; it runs its queries directly with parameterized SQL.
--
--  ⚠️  SECURITY WARNING
--  run_query() executes an arbitrary SQL string. That is convenient
--  for a class demo but is effectively a SQL-injection surface and
--  must NEVER be exposed in production or to untrusted callers.
--  It is provided here only so the original coursework app can be
--  reproduced. Keep Row-Level Security enabled and do not grant this
--  function to anon/public roles.
-- ============================================================

CREATE OR REPLACE FUNCTION run_query(query_text TEXT)
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    EXECUTE 'SELECT json_agg(t) FROM (' || query_text || ') t' INTO result;
    RETURN result;
END;
$$ LANGUAGE plpgsql;
