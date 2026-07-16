-- ============================================================
--  Dating-App Relational Database — Trigger
--  Apply AFTER seed.sql.
--
--  Why after seeding: this trigger auto-creates a Match whenever a
--  right-swipe is reciprocated. The seed file already inserts the
--  intended Match rows explicitly, so installing the trigger first
--  would cause the bulk swipe load to ALSO generate matches and
--  duplicate them. Installing it here means the seed loads cleanly
--  and the trigger governs matches created from that point on.
-- ============================================================

CREATE OR REPLACE FUNCTION create_match_after_swipe() RETURNS TRIGGER AS $$
BEGIN
    -- Only a right-swipe can complete a match.
    IF NEW.Direction = 'Right' THEN
        INSERT INTO public.Match (User1ID, User2ID, DateTime)
        SELECT LEAST(NEW.SwiperUserID, NEW.SwipedUserID),
               GREATEST(NEW.SwiperUserID, NEW.SwipedUserID),
               CURRENT_TIMESTAMP
        -- ...only if the other user has already right-swiped this user...
        WHERE EXISTS (
            SELECT 1 FROM public.Swipe
            WHERE SwiperUserID = NEW.SwipedUserID
              AND SwipedUserID = NEW.SwiperUserID
              AND Direction = 'Right'
        )
        -- ...and the pair is not already matched.
        AND NOT EXISTS (
            SELECT 1 FROM public.Match
            WHERE User1ID = LEAST(NEW.SwiperUserID, NEW.SwipedUserID)
              AND User2ID = GREATEST(NEW.SwiperUserID, NEW.SwipedUserID)
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER create_match_after_swipe
AFTER INSERT ON public.Swipe
FOR EACH ROW
EXECUTE FUNCTION create_match_after_swipe();
