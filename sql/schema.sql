-- ============================================================
--  Dating-App Relational Database — Schema
--  PostgreSQL 13+ with the PostGIS extension.
--  Run order: schema.sql -> seed.sql -> triggers.sql -> queries.sql
-- ============================================================

-- PostGIS provides the GEOMETRY type used for user locations.
CREATE EXTENSION IF NOT EXISTS postgis;

-- ---------- Enumerated types (constrained domains) ----------
CREATE TYPE gender_type             AS ENUM ('Male', 'Female', 'Non-binary', 'Other');
CREATE TYPE relationship_intent_type AS ENUM ('Casual', 'Serious', 'Friendship', 'Other');
CREATE TYPE tier_type               AS ENUM ('Free', 'Plus', 'Gold', 'Platinum');
CREATE TYPE direction_type          AS ENUM ('Left', 'Right', 'Super');
CREATE TYPE status_type             AS ENUM ('Pending', 'Resolved');

-- ---------- Core tables ----------
-- "User" is quoted because USER is a reserved word in SQL.
CREATE TABLE public."User" (
    UserID             SERIAL PRIMARY KEY,
    PasswordHash       VARCHAR(255),
    Email              VARCHAR(255) UNIQUE NOT NULL,
    Name               VARCHAR(100),
    Age                INTEGER CHECK (Age >= 18),          -- platform is 18+
    Gender             gender_type,
    InterestedIn       VARCHAR(255),
    SexualOrientation  VARCHAR(100),
    RelationshipIntent relationship_intent_type,
    Interests          TEXT,
    Bio                TEXT,
    Photos             TEXT,
    Location           GEOMETRY(POINT)                     -- lon/lat point (PostGIS)
);

CREATE TABLE public.Subscription (
    SubscriptionID SERIAL PRIMARY KEY,
    UserID         INTEGER,
    Tier           tier_type NOT NULL,
    StartDate      DATE NOT NULL,
    EndDate        DATE,
    IsActive       BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (UserID) REFERENCES public."User"(UserID) ON DELETE CASCADE
);

CREATE TABLE public.Swipe (
    SwipeID      SERIAL PRIMARY KEY,
    SwiperUserID INTEGER NOT NULL,
    SwipedUserID INTEGER NOT NULL,
    Direction    direction_type NOT NULL,                 -- Left / Right / Super
    DateTime     TIMESTAMP NOT NULL,
    FOREIGN KEY (SwiperUserID) REFERENCES public."User"(UserID),
    FOREIGN KEY (SwipedUserID) REFERENCES public."User"(UserID)
);

CREATE TABLE public.Match (
    MatchID  SERIAL PRIMARY KEY,
    User1ID  INTEGER NOT NULL,
    User2ID  INTEGER NOT NULL,
    DateTime TIMESTAMP NOT NULL,
    FOREIGN KEY (User1ID) REFERENCES public."User"(UserID),
    FOREIGN KEY (User2ID) REFERENCES public."User"(UserID),
    -- Store each pair once in a canonical order (smaller id first).
    CONSTRAINT user_order CHECK (User1ID < User2ID)
);

CREATE TABLE public.Message (
    MessageID  SERIAL PRIMARY KEY,
    MatchID    INTEGER NOT NULL,
    SendUserID INTEGER NOT NULL,
    Content    TEXT NOT NULL,
    DateTime   TIMESTAMP NOT NULL,
    FOREIGN KEY (MatchID)    REFERENCES public.Match(MatchID) ON DELETE CASCADE,
    FOREIGN KEY (SendUserID) REFERENCES public."User"(UserID)
);

CREATE TABLE public.Report (
    ReportID       SERIAL PRIMARY KEY,
    ReporterUserID INTEGER NOT NULL,
    ReportedUserID INTEGER NOT NULL,
    Reason         VARCHAR(255) NOT NULL,
    DateTime       TIMESTAMP NOT NULL,
    Status         status_type DEFAULT 'Pending',
    FOREIGN KEY (ReporterUserID) REFERENCES public."User"(UserID),
    FOREIGN KEY (ReportedUserID) REFERENCES public."User"(UserID)
);

-- ---------- Indexes ----------
CREATE INDEX idx_swipe_datetime  ON public.Swipe(DateTime);
CREATE INDEX idx_message_datetime ON public.Message(DateTime);
CREATE INDEX idx_report_datetime ON public.Report(DateTime);
CREATE INDEX idx_swipe_users     ON public.Swipe(SwiperUserID, SwipedUserID);
CREATE INDEX idx_user_location   ON public."User" USING GIST (Location);  -- spatial index

-- ---------- Views ----------
CREATE VIEW public.ActiveSubscriptions AS
SELECT u.UserID, u.Name, s.Tier, s.StartDate
FROM public."User" u
JOIN public.Subscription s ON u.UserID = s.UserID
WHERE s.IsActive = TRUE;

CREATE VIEW public.PendingReports AS
SELECT * FROM public.Report WHERE Status = 'Pending';

CREATE VIEW public.UserMatchCounts AS
SELECT u.UserID, u.Name, COUNT(DISTINCT m.MatchID) AS MatchCount
FROM public."User" u
LEFT JOIN public.Match m ON u.UserID = m.User1ID OR u.UserID = m.User2ID
GROUP BY u.UserID;
