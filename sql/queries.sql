-- ============================================================
--  Dating-App Relational Database — Analytical query showcase
--  20 queries + 2 temporary-table demos. Run after schema + seed.
--  Highlights: window functions (RANK, PARTITION BY, running totals),
--  ROLLUP, non-recursive and RECURSIVE CTEs, subqueries, set logic,
--  and a PostGIS spatial proximity query.
-- ============================================================

-- Query 1 — Retrieve all users above 25 years old.
-- Targets mature users for age-specific features/marketing.
SELECT userid, name, age FROM public."User" WHERE age > 25;

-- Query 2 — Active subscriptions and their users.
-- Analyzes the premium base and retention (names + tiers of active subs).
SELECT u.name, s.tier FROM public."User" u JOIN public.subscription s ON u.userid = s.userid WHERE s.isactive = TRUE;

-- Query 3 — Swipes per user, ordered descending.
-- Engagement metric identifying the most active swipers.
SELECT swiperuserid, COUNT(*) AS "SwipeCount" FROM public.swipe GROUP BY swiperuserid ORDER BY "SwipeCount" DESC;

-- Query 4 — All matches with the paired user names.
-- Verifies mutual likes / match formation.
SELECT m.matchid, u1.name AS "User1", u2.name AS "User2" FROM public.match m JOIN public."User" u1 ON m.user1id = u1.userid JOIN public."User" u2 ON m.user2id = u2.userid;

-- Query 5 — Messages for a specific match (MatchID 1), ordered by time.
-- Retrieves a conversation history.
SELECT senduserid, content, datetime FROM public.message WHERE matchid = 1 ORDER BY datetime;

-- Query 6 — Pending reports, newest first.
-- Moderation queue prioritization.
SELECT reportid, reporteruserid, reporteduserid, reason, datetime FROM public.report WHERE status = 'Pending' ORDER BY datetime DESC;

-- Query 7 — Active Platinum subscribers.
-- Gates access to top-tier features.
SELECT u.userid, u.name FROM public."User" u JOIN public.subscription s ON u.userid = s.userid WHERE s.tier = 'Platinum' AND s.isactive = TRUE;

-- Query 8 — Rank users by number of matches (window function).
-- Leaderboard of most-matched users.
SELECT u.userid, u.name, COUNT(m.matchid) AS "MatchCount", RANK() OVER (ORDER BY COUNT(m.matchid) DESC) AS "Rank" FROM public."User" u LEFT JOIN public.match m ON u.userid = m.user1id OR u.userid = m.user2id GROUP BY u.userid;

-- Query 9 — Swipes by gender and direction with ROLLUP (subtotals + grand total).
-- Demographic swipe-behavior analytics.
SELECT u.gender, s.direction, COUNT(*) AS "Count" FROM public.swipe s JOIN public."User" u ON s.swiperuserid = u.userid GROUP BY ROLLUP(u.gender, s.direction);

-- Query 10 — CTE: users who have both swiped and been reported.
-- Safety analysis of active-but-flagged users.
WITH Swipers AS (SELECT DISTINCT swiperuserid FROM public.swipe) SELECT DISTINCT r.reporteduserid FROM public.report r JOIN Swipers s ON r.reporteduserid = s.swiperuserid;

-- Query 11 — Users with more matches than the per-user average (subquery).
-- Highlights the most successful daters.
SELECT u.userid, u.name, COUNT(m.matchid) AS "MatchCount" FROM public."User" u LEFT JOIN public.match m ON u.userid = m.user1id OR u.userid = m.user2id GROUP BY u.userid HAVING COUNT(m.matchid) > (SELECT AVG("MatchCount") FROM (SELECT COUNT(m.matchid) AS "MatchCount" FROM public.match m GROUP BY CASE WHEN user1id < user2id THEN user1id ELSE user2id END) AS sub);

-- Query 12 — Running total of messages over time (window function).
-- Monitors messaging-activity trends.
SELECT datetime, COUNT(*) OVER (ORDER BY datetime) AS "RunningTotal" FROM public.message;

-- Query 13 — Average age by gender.
-- User-base composition.
SELECT gender, AVG(age) AS "AvgAge" FROM public."User" GROUP BY gender;

-- Query 14 — Users who received super likes, by count descending.
-- Identifies popular profiles to feature.
SELECT swipeduserid, COUNT(*) AS "SuperLikes" FROM public.swipe WHERE direction = 'Super' GROUP BY swipeduserid ORDER BY "SuperLikes" DESC;

-- Query 15 — Reports by status and reason with ROLLUP.
-- Moderation statistics / report trends.
SELECT status, reason, COUNT(*) AS "Count" FROM public.report GROUP BY ROLLUP(status, reason);

-- Query 16 — RECURSIVE CTE: chains of matches (A–B, B–C, ...).
-- Explores social connectivity up to depth 3.
WITH RECURSIVE MatchChain AS (
    SELECT user1id, user2id, 1 AS depth
    FROM public.match
    UNION
    SELECT m.user1id, m.user2id, mc.depth + 1
    FROM public.match m
    JOIN MatchChain mc ON m.user1id = mc.user2id
    WHERE mc.depth < 3
) SELECT user1id, user2id, depth FROM MatchChain;

-- Query 17 — Rank users by match count WITHIN each gender (PARTITION BY).
-- Gender-specific leaderboards.
SELECT u.userid, u.name, u.gender, COUNT(m.matchid) AS "MatchCount",
       RANK() OVER (PARTITION BY u.gender ORDER BY COUNT(m.matchid) DESC) AS "GenderRank"
FROM public."User" u
LEFT JOIN public.match m ON u.userid = m.user1id OR u.userid = m.user2id
GROUP BY u.userid, u.gender;

-- Query 18 — Users near a point (PostGIS ST_Distance around NYC).
-- Proximity-based matching. NOTE: Location is GEOMETRY (degree units),
-- so the threshold is in degrees, not meters — see docs/SCHEMA.md.
SELECT userid, name
FROM public."User"
WHERE ST_Distance(location, ST_GeomFromText('POINT(-74.0060 40.7128)')) < 50000;

-- Query 19 — Swipes per day.
-- Peak-usage / activity trends.
SELECT DATE(datetime) AS "SwipeDate", COUNT(*) AS "SwipeCount"
FROM public.swipe
GROUP BY DATE(datetime)
ORDER BY "SwipeDate";

-- Query 20 — Users with no swipes or matches (anti-join).
-- Re-engagement targeting for inactive users.
SELECT u.userid, u.name
FROM public."User" u
LEFT JOIN public.swipe s ON u.userid = s.swiperuserid
LEFT JOIN public.match m ON u.userid = m.user1id OR u.userid = m.user2id
WHERE s.swipeid IS NULL AND m.matchid IS NULL;

-- ============================================================
--  Temporary-table demonstrations (session-scoped)
-- ============================================================

-- Temp 1 — High-engagement users (matches > 0) with their swipe counts.
CREATE TEMPORARY TABLE TempHighEngagement AS
SELECT u.UserID, u.Name, COUNT(DISTINCT m.MatchID) AS MatchCount,
       (SELECT COUNT(*) FROM public.Swipe WHERE SwiperUserID = u.UserID) AS SwipeCount
FROM public."User" u
LEFT JOIN public.Match m ON u.UserID = m.User1ID OR u.UserID = m.User2ID
GROUP BY u.UserID
HAVING COUNT(DISTINCT m.MatchID) > 0;

-- Temp 2 — Users older than 25.
CREATE TEMPORARY TABLE TempAdultUsers AS
SELECT * FROM public."User" WHERE Age > 25;
