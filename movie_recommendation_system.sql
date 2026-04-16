-- Movie Recommendation & Rating Analysis System

DROP TABLE IF EXISTS Watch_History;
DROP TABLE IF EXISTS Ratings;
DROP TABLE IF EXISTS Movies;
DROP TABLE IF EXISTS Users;

-- 1) Schema
CREATE TABLE Users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 10)
);

CREATE TABLE Movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    genre VARCHAR(50) NOT NULL
);

CREATE TABLE Ratings (
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    rating DECIMAL(2,1) NOT NULL CHECK (rating BETWEEN 1.0 AND 5.0),
    PRIMARY KEY (user_id, movie_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id)
);

CREATE TABLE Watch_History (
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    watch_date DATE NOT NULL,
    PRIMARY KEY (user_id, movie_id, watch_date),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id)
);

-- Helpful indexes for analysis/recommendation queries
CREATE INDEX idx_ratings_movie ON Ratings(movie_id);
CREATE INDEX idx_watch_history_movie_date ON Watch_History(movie_id, watch_date);
CREATE INDEX idx_watch_history_user ON Watch_History(user_id);

-- 2) Dummy Data
INSERT INTO Users (user_id, name, age) VALUES
(1, 'Aarav', 22),
(2, 'Priya', 28),
(3, 'Rohan', 24),
(4, 'Neha', 31),
(5, 'Vikram', 27),
(6, 'Sana', 21),
(7, 'Kabir', 35),
(8, 'Meera', 26);

INSERT INTO Movies (movie_id, title, genre) VALUES
(101, 'Inception', 'Sci-Fi'),
(102, 'The Dark Knight', 'Action'),
(103, 'Interstellar', 'Sci-Fi'),
(104, 'Dangal', 'Drama'),
(105, '3 Idiots', 'Comedy'),
(106, 'Zindagi Na Milegi Dobara', 'Drama'),
(107, 'Avengers: Endgame', 'Action'),
(108, 'The Pursuit of Happyness', 'Drama'),
(109, 'The Hangover', 'Comedy'),
(110, 'Shutter Island', 'Thriller'),
(111, 'Parasite', 'Thriller'),
(112, 'Your Name', 'Animation');

INSERT INTO Ratings (user_id, movie_id, rating) VALUES
(1,101,4.8),(1,102,4.9),(1,103,4.7),(1,105,4.2),(1,110,4.5),
(2,101,4.5),(2,104,4.8),(2,105,4.6),(2,106,4.3),(2,112,4.7),
(3,102,4.7),(3,103,4.9),(3,107,4.8),(3,110,4.4),(3,111,4.6),
(4,104,4.9),(4,106,4.5),(4,108,4.6),(4,105,4.4),(4,111,4.8),
(5,101,4.2),(5,107,4.9),(5,102,4.6),(5,109,4.0),(5,110,4.3),
(6,103,4.8),(6,112,4.9),(6,105,4.3),(6,106,4.2),(6,111,4.7),
(7,102,4.8),(7,104,4.4),(7,108,4.7),(7,110,4.6),(7,111,4.9),
(8,101,4.6),(8,103,4.7),(8,112,4.8),(8,109,4.2),(8,105,4.5);

INSERT INTO Watch_History (user_id, movie_id, watch_date) VALUES
(1,101,'2026-03-01'),(1,102,'2026-03-03'),(1,103,'2026-03-07'),(1,105,'2026-03-10'),(1,110,'2026-04-01'),
(2,101,'2026-03-04'),(2,104,'2026-03-06'),(2,105,'2026-03-09'),(2,106,'2026-03-20'),(2,112,'2026-04-10'),
(3,102,'2026-03-02'),(3,103,'2026-03-05'),(3,107,'2026-03-12'),(3,110,'2026-03-28'),(3,111,'2026-04-12'),
(4,104,'2026-03-01'),(4,106,'2026-03-11'),(4,108,'2026-03-19'),(4,105,'2026-03-30'),(4,111,'2026-04-13'),
(5,101,'2026-03-08'),(5,107,'2026-03-15'),(5,102,'2026-03-18'),(5,109,'2026-03-29'),(5,110,'2026-04-11'),
(6,103,'2026-03-09'),(6,112,'2026-03-16'),(6,105,'2026-03-21'),(6,106,'2026-03-25'),(6,111,'2026-04-14'),
(7,102,'2026-03-14'),(7,104,'2026-03-22'),(7,108,'2026-03-24'),(7,110,'2026-03-31'),(7,111,'2026-04-15'),
(8,101,'2026-03-13'),(8,103,'2026-03-17'),(8,112,'2026-03-23'),(8,109,'2026-03-27'),(8,105,'2026-04-08');

-- 3) Key Tasks / Analysis Queries

-- A) Top-rated movies (minimum 3 ratings for reliability)
SELECT
    m.movie_id,
    m.title,
    m.genre,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    COUNT(*) AS rating_count
FROM Movies m
JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title, m.genre
HAVING COUNT(*) >= 3
ORDER BY avg_rating DESC, rating_count DESC
LIMIT 10;

-- B) Most popular genres (by number of watches)
SELECT
    m.genre,
    COUNT(*) AS total_watches,
    COUNT(DISTINCT wh.user_id) AS unique_viewers
FROM Watch_History wh
JOIN Movies m ON m.movie_id = wh.movie_id
GROUP BY m.genre
ORDER BY total_watches DESC, unique_viewers DESC;

-- C) Recommend movies based on similar users
-- Replace target user id in the first CTE (currently user_id = 1).
WITH target_user AS (
    SELECT 1 AS user_id
),
similar_users AS (
    SELECT
        r2.user_id AS similar_user_id,
        COUNT(*) AS common_movies,
        ROUND(AVG(ABS(r1.rating - r2.rating)), 2) AS avg_rating_distance
    FROM Ratings r1
    JOIN Ratings r2
      ON r1.movie_id = r2.movie_id
     AND r1.user_id <> r2.user_id
    JOIN target_user t ON r1.user_id = t.user_id
    GROUP BY r2.user_id
    HAVING COUNT(*) >= 2
),
candidate_movies AS (
    SELECT
        r.movie_id,
        AVG(r.rating) AS weighted_score,
        COUNT(*) AS supporters
    FROM Ratings r
    JOIN similar_users su ON su.similar_user_id = r.user_id
    LEFT JOIN Ratings target_r
      ON target_r.user_id = (SELECT user_id FROM target_user)
     AND target_r.movie_id = r.movie_id
    WHERE target_r.movie_id IS NULL
    GROUP BY r.movie_id
)
SELECT
    m.movie_id,
    m.title,
    m.genre,
    ROUND(cm.weighted_score, 2) AS predicted_score,
    cm.supporters
FROM candidate_movies cm
JOIN Movies m ON m.movie_id = cm.movie_id
ORDER BY predicted_score DESC, supporters DESC
LIMIT 5;

-- D) Analyze user behavior patterns
-- 1. How active is each user?
SELECT
    u.user_id,
    u.name,
    COUNT(wh.movie_id) AS total_watches,
    COUNT(DISTINCT m.genre) AS genre_diversity,
    ROUND(AVG(r.rating), 2) AS avg_rating_given
FROM Users u
LEFT JOIN Watch_History wh ON wh.user_id = u.user_id
LEFT JOIN Movies m ON m.movie_id = wh.movie_id
LEFT JOIN Ratings r ON r.user_id = u.user_id
GROUP BY u.user_id, u.name
ORDER BY total_watches DESC, genre_diversity DESC;

-- 2. Preferred genre per user (most watched)
WITH genre_counts AS (
    SELECT
        wh.user_id,
        m.genre,
        COUNT(*) AS watches,
        ROW_NUMBER() OVER (PARTITION BY wh.user_id ORDER BY COUNT(*) DESC, m.genre) AS rn
    FROM Watch_History wh
    JOIN Movies m ON m.movie_id = wh.movie_id
    GROUP BY wh.user_id, m.genre
)
SELECT
    u.user_id,
    u.name,
    gc.genre AS favorite_genre,
    gc.watches
FROM genre_counts gc
JOIN Users u ON u.user_id = gc.user_id
WHERE gc.rn = 1
ORDER BY u.user_id;

-- E) Detect trending movies
-- Trend score = watches in last 15 days from latest date in data.
WITH max_date AS (
    SELECT MAX(watch_date) AS latest_date FROM Watch_History
),
recent_window AS (
    SELECT
        wh.movie_id,
        COUNT(*) AS recent_watches
    FROM Watch_History wh
    JOIN max_date md ON wh.watch_date >= md.latest_date - INTERVAL '15 days'
    GROUP BY wh.movie_id
),
all_time AS (
    SELECT
        movie_id,
        COUNT(*) AS total_watches
    FROM Watch_History
    GROUP BY movie_id
)
SELECT
    m.movie_id,
    m.title,
    m.genre,
    COALESCE(rw.recent_watches, 0) AS recent_watches,
    at.total_watches
FROM Movies m
LEFT JOIN recent_window rw ON rw.movie_id = m.movie_id
LEFT JOIN all_time at ON at.movie_id = m.movie_id
ORDER BY recent_watches DESC, at.total_watches DESC, m.title;

