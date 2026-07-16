-- ============================================================
--  Dating-App Relational Database — Synthetic seed data
--  Fully fictional: names, emails (@example.com) and password
--  placeholders are made up for demonstration only.
--  Load AFTER schema.sql and BEFORE triggers.sql so the explicit
--  Match rows below load exactly as intended (see triggers.sql).
-- ============================================================

-- ---------- User: 20 records ----------
INSERT INTO public."User" (PasswordHash, Email, Name, Age, Gender, InterestedIn, SexualOrientation, RelationshipIntent, Interests, Bio, Photos, Location) VALUES
('hash1', 'user1@example.com', 'Alice Smith', 25, 'Female', 'Male,Non-binary', 'Straight', 'Serious', 'Hiking,Music', 'Love adventures and good music!', 'photo1.jpg', ST_GeomFromText('POINT(-74.0060 40.7128)')),
('hash2', 'user2@example.com', 'Bob Johnson', 30, 'Male', 'Female', 'Straight', 'Casual', 'Gaming,Travel', 'Laid-back gamer exploring the world.', 'photo2.jpg', ST_GeomFromText('POINT(-73.9900 40.7300)')),
('hash3', 'user3@example.com', 'Charlie Brown', 28, 'Male', 'Female,Non-binary', 'Bisexual', 'Friendship', 'Cooking,Art', 'Foodie and art lover.', 'photo3.jpg', ST_GeomFromText('POINT(-73.9800 40.7500)')),
('hash4', 'user4@example.com', 'Diana Lee', 22, 'Female', 'Male,Female', 'Bisexual', 'Serious', 'Yoga,Reading', 'Seeking meaningful connections.', 'photo4.jpg', ST_GeomFromText('POINT(-74.0000 40.7200)')),
('hash5', 'user5@example.com', 'Emma Davis', 27, 'Non-binary', 'Male,Female,Non-binary', 'Pansexual', 'Other', 'Photography,Tech', 'Capturing life one photo at a time.', 'photo5.jpg', ST_GeomFromText('POINT(-73.9700 40.7400)')),
('hash6', 'user6@example.com', 'Frank Wilson', 35, 'Male', 'Female', 'Straight', 'Serious', 'Sports,Cycling', 'Fitness enthusiast looking for a partner.', 'photo6.jpg', ST_GeomFromText('POINT(-74.0100 40.7100)')),
('hash7', 'user7@example.com', 'Grace Kim', 24, 'Female', 'Male', 'Straight', 'Casual', 'Dancing,Fashion', 'Dance like nobody’s watching!', 'photo7.jpg', ST_GeomFromText('POINT(-73.9600 40.7600)')),
('hash8', 'user8@example.com', 'Henry Adams', 29, 'Male', 'Female,Non-binary', 'Bisexual', 'Friendship', 'Movies,Books', 'Cinephile and bookworm.', 'photo8.jpg', ST_GeomFromText('POINT(-74.0200 40.7000)')),
('hash9', 'user9@example.com', 'Isabella Chen', 26, 'Female', 'Male,Female', 'Bisexual', 'Serious', 'Travel,Food', 'Exploring new places and cuisines.', 'photo9.jpg', ST_GeomFromText('POINT(-73.9500 40.7800)')),
('hash10', 'user10@example.com', 'Jack Miller', 31, 'Male', 'Female', 'Straight', 'Casual', 'Music,Sports', 'Live music and sports vibes.', 'photo10.jpg', ST_GeomFromText('POINT(-74.0300 40.6900)')),
('hash11', 'user11@example.com', 'Kelly Zhang', 23, 'Female', 'Male,Non-binary', 'Pansexual', 'Friendship', 'Art,Tech', 'Creative techie.', 'photo11.jpg', ST_GeomFromText('POINT(-73.9400 40.7700)')),
('hash12', 'user12@example.com', 'Liam Nguyen', 32, 'Male', 'Female', 'Straight', 'Serious', 'Cooking,Travel', 'Cooking my way around the world.', 'photo12.jpg', ST_GeomFromText('POINT(-74.0400 40.6800)')),
('hash13', 'user13@example.com', 'Mia Patel', 28, 'Female', 'Male,Female', 'Bisexual', 'Casual', 'Fitness,Yoga', 'Stay fit, stay happy.', 'photo13.jpg', ST_GeomFromText('POINT(-73.9300 40.7900)')),
('hash14', 'user14@example.com', 'Noah Kim', 27, 'Male', 'Female,Non-binary', 'Pansexual', 'Friendship', 'Gaming,Movies', 'Gamer and movie buff.', 'photo14.jpg', ST_GeomFromText('POINT(-74.0500 40.6700)')),
('hash15', 'user15@example.com', 'Olivia Wu', 24, 'Female', 'Male', 'Straight', 'Serious', 'Reading,Art', 'Book lover and art enthusiast.', 'photo15.jpg', ST_GeomFromText('POINT(-73.9200 40.8000)')),
('hash16', 'user16@example.com', 'Peter Yang', 29, 'Male', 'Female', 'Straight', 'Casual', 'Sports,Tech', 'Tech guy who loves sports.', 'photo16.jpg', ST_GeomFromText('POINT(-74.0600 40.6600)')),
('hash17', 'user17@example.com', 'Quinn Lopez', 26, 'Non-binary', 'Male,Female,Non-binary', 'Pansexual', 'Other', 'Music,Photography', 'Music is my escape.', 'photo17.jpg', ST_GeomFromText('POINT(-73.9100 40.8100)')),
('hash18', 'user18@example.com', 'Rachel Green', 30, 'Female', 'Male', 'Straight', 'Serious', 'Fashion,Travel', 'Chasing style and adventure.', 'photo18.jpg', ST_GeomFromText('POINT(-74.0700 40.6500)')),
('hash19', 'user19@example.com', 'Sam Carter', 33, 'Male', 'Female,Non-binary', 'Bisexual', 'Friendship', 'Cooking,Movies', 'Cooking up a storm!', 'photo19.jpg', ST_GeomFromText('POINT(-73.9000 40.8200)')),
('hash20', 'user20@example.com', 'Tina Brooks', 25, 'Female', 'Male,Female', 'Bisexual', 'Casual', 'Dancing,Yoga', 'Dance and yoga keep me grounded.', 'photo20.jpg', ST_GeomFromText('POINT(-74.0800 40.6400)'));

-- ---------- Subscription: 20 records ----------
INSERT INTO public.Subscription (UserID, Tier, StartDate, EndDate, IsActive) VALUES
(1, 'Plus', '2025-01-01', '2026-01-01', TRUE),
(2, 'Platinum', '2025-01-02', NULL, TRUE),
(3, 'Plus', '2025-01-03', '2025-07-03', TRUE),
(4, 'Platinum', '2025-01-04', NULL, TRUE),
(5, 'Platinum', '2025-01-05', '2026-01-05', TRUE),
(6, 'Free', '2025-01-06', NULL, TRUE),
(7, 'Gold', '2025-01-07', '2025-07-07', TRUE),
(8, 'Free', '2025-01-08', NULL, TRUE),
(9, 'Plus', '2025-01-09', '2026-01-09', TRUE),
(10, 'Gold', '2025-01-10', NULL, TRUE),
(11, 'Platinum', '2025-01-11', '2025-07-11', TRUE),
(12, 'Free', '2025-01-12', NULL, TRUE),
(13, 'Plus', '2025-01-13', '2026-01-13', TRUE),
(14, 'Gold', '2025-01-14', NULL, TRUE),
(15, 'Free', '2025-01-15', NULL, TRUE),
(16, 'Plus', '2025-01-16', '2025-07-16', TRUE),
(17, 'Platinum', '2025-01-17', NULL, TRUE),
(18, 'Gold', '2025-01-18', '2026-01-18', TRUE),
(19, 'Free', '2025-01-19', NULL, TRUE),
(20, 'Plus', '2025-01-20', '2025-07-20', TRUE);

-- ---------- Swipe: 36 records ----------
INSERT INTO public.Swipe (SwiperUserID, SwipedUserID, Direction, DateTime) VALUES
(1, 2, 'Right', '2025-05-01 10:00:00'),
(2, 1, 'Right', '2025-05-01 10:05:00'),
(1, 3, 'Left', '2025-05-01 10:10:00'),
(3, 1, 'Right', '2025-05-01 10:15:00'),
(2, 4, 'Right', '2025-05-01 11:00:00'),
(4, 2, 'Right', '2025-05-01 11:05:00'),
(3, 5, 'Super', '2025-05-01 12:00:00'),
(5, 3, 'Right', '2025-05-01 12:05:00'),
(4, 6, 'Left', '2025-05-01 13:00:00'),
(6, 4, 'Right', '2025-05-01 13:05:00'),
(5, 7, 'Right', '2025-05-01 14:00:00'),
(7, 5, 'Right', '2025-05-01 14:05:00'),
(6, 8, 'Right', '2025-05-01 15:00:00'),
(8, 6, 'Right', '2025-05-01 15:05:00'),
(7, 9, 'Left', '2025-05-01 16:00:00'),
(9, 7, 'Right', '2025-05-01 16:05:00'),
(8, 10, 'Right', '2025-05-01 17:00:00'),
(10, 8, 'Right', '2025-05-01 17:05:00'),
(9, 11, 'Right', '2025-05-01 18:00:00'),
(11, 9, 'Right', '2025-05-01 18:05:00'),
(10, 12, 'Left', '2025-05-01 19:00:00'),
(12, 10, 'Right', '2025-05-01 19:05:00'),
(11, 13, 'Right', '2025-05-01 20:00:00'),
(13, 11, 'Right', '2025-05-01 20:05:00'),
(12, 14, 'Super', '2025-05-01 21:00:00'),
(14, 12, 'Right', '2025-05-01 21:05:00'),
(13, 15, 'Left', '2025-05-01 22:00:00'),
(15, 13, 'Right', '2025-05-01 22:05:00'),
(14, 16, 'Right', '2025-05-01 23:00:00'),
(16, 14, 'Right', '2025-05-01 23:05:00'),
(15, 17, 'Right', '2025-05-02 00:00:00'),
(17, 15, 'Right', '2025-05-02 00:05:00'),
(16, 18, 'Left', '2025-05-02 01:00:00'),
(18, 16, 'Right', '2025-05-02 01:05:00'),
(17, 19, 'Right', '2025-05-02 02:00:00'),
(19, 17, 'Right', '2025-05-02 02:05:00');

-- ---------- Match: 15 records ----------
INSERT INTO public.Match (User1ID, User2ID, DateTime) VALUES
(1, 2, '2025-05-01 10:05:00'),
(2, 4, '2025-05-01 11:05:00'),
(3, 5, '2025-05-01 12:05:00'),
(4, 6, '2025-05-01 13:05:00'),
(5, 7, '2025-05-01 14:05:00'),
(6, 8, '2025-05-01 15:05:00'),
(7, 9, '2025-05-01 16:05:00'),
(8, 10, '2025-05-01 17:05:00'),
(9, 11, '2025-05-01 18:05:00'),
(10, 12, '2025-05-01 19:05:00'),
(11, 13, '2025-05-01 20:05:00'),
(12, 14, '2025-05-01 21:05:00'),
(13, 15, '2025-05-01 22:05:00'),
(14, 16, '2025-05-01 23:05:00'),
(15, 17, '2025-05-02 00:05:00');

-- ---------- Message: 15 records ----------
INSERT INTO public.Message (MatchID, SendUserID, Content, DateTime) VALUES
(1, 1, 'Hey, loved your bio!', '2025-05-01 10:10:00'),
(1, 2, 'Thanks! Wanna grab coffee?', '2025-05-01 10:15:00'),
(2, 2, 'Hi, you into hiking?', '2025-05-01 11:10:00'),
(2, 4, 'Yeah, love it! Favorite trail?', '2025-05-01 11:15:00'),
(3, 3, 'Your photos are amazing!', '2025-05-01 12:10:00'),
(3, 5, 'Thanks! You into photography?', '2025-05-01 12:15:00'),
(4, 4, 'Hey, cool profile!', '2025-05-01 13:10:00'),
(4, 6, 'Thanks, you too!', '2025-05-01 13:15:00'),
(5, 5, 'Love your vibe!', '2025-05-01 14:10:00'),
(5, 7, 'Haha, thanks! What’s up?', '2025-05-01 14:15:00'),
(6, 6, 'Hey, movie fan?', '2025-05-01 15:10:00'),
(6, 8, 'Totally! Favorite genre?', '2025-05-01 15:15:00'),
(7, 7, 'Your bio is fun!', '2025-05-01 16:10:00'),
(7, 9, 'Thanks! Let’s chat.', '2025-05-01 16:15:00'),
(8, 8, 'Hey, what’s good?', '2025-05-01 17:10:00');

-- ---------- Report: 15 records ----------
INSERT INTO public.Report (ReporterUserID, ReportedUserID, Reason, DateTime, Status) VALUES
(1, 2, 'Inappropriate behavior', '2025-05-01 17:00:00', 'Pending'),
(2, 3, 'Spam', '2025-05-02 17:00:00', 'Pending'),
(3, 4, 'Inappropriate content', '2025-05-03 17:00:00', 'Pending'),
(4, 5, 'Fake profile', '2025-05-04 17:00:00', 'Resolved'),
(5, 6, 'Harassment', '2025-05-05 17:00:00', 'Pending'),
(6, 7, 'Spam', '2025-05-06 17:00:00', 'Resolved'),
(7, 8, 'Inappropriate behavior', '2025-05-07 17:00:00', 'Pending'),
(8, 9, 'Fake profile', '2025-05-08 17:00:00', 'Resolved'),
(9, 10, 'Harassment', '2025-05-09 17:00:00', 'Pending'),
(10, 11, 'Spam', '2025-05-10 17:00:00', 'Pending'),
(11, 12, 'Inappropriate content', '2025-05-11 17:00:00', 'Resolved'),
(12, 13, 'Fake profile', '2025-05-12 17:00:00', 'Pending'),
(13, 14, 'Harassment', '2025-05-13 17:00:00', 'Pending'),
(14, 15, 'Spam', '2025-05-14 17:00:00', 'Resolved'),
(15, 16, 'Inappropriate behavior', '2025-05-15 17:00:00', 'Pending');
