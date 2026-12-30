USE sql_projectp3;

DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
	artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(255),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel_us VARCHAR(255),
    views FLOAT, 
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    streams BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);


    SELECT * from spotify limit 5;

-- EDA- Exploratory data analysis--

-- check number of rows-- 
SELECT COUNT(*) FROM spotify; 
-- check number of artist-- 
SELECT COUNT(DISTINCT artist) FROM spotify;

-- check number of albums we have-- 
SELECT COUNT(DISTINCT album) FROM spotify;

-- check album types-- 
SELECT DISTINCT album_type FROM spotify; 

-- Check maximum min duration -- 
SELECT MAX(duration_min) FROM spotify;
SELECT MIN(duration_min) FROM spotify; 
SELECT MIN(duration_min) FROM spotify WHERE duration_min!= 0; 

-- We found there are certain songs whos' duration is 0 so we need to dlt them or deal with them --
SELECT * FROM spotify WHERE duration_min=0;

DELETE FROM spotify WHERE duration_min=0;
SELECT * FROM spotify WHERE duration_min=0;

-- Data Analysis --
-- 1. Retrieve the names of all tracks that have more than 1 billion streams --
SELECT * FROM spotify WHERE streams>1000000000;

-- 2 List all albums along with their respective artist--
SELECT 
	DISTINCT album, artist
FROM spotify ORDER BY 1; 

-- 3 Get the total number of comments for tracks where licensed=True --
SELECT SUM(comments) AS `Total Comments` FROM spotify WHERE licensed=True;

-- 4. Find all tracks that belong to the album type single --
SELECT track  FROM spotify WHERE album_type='single';

-- 5. Count the total number of tracks by each artists --
SELECT artist, COUNT(*) as TotalTracks from spotify
GROUP BY artist ORDER BY TotalTracks;

-- Mid Level-- 
-- Q6. Calculate the average danceability of tracks in each album --
SELECT album, avg(danceability) as Avg_dance FROM spotify
GROUP BY album ORDER BY 2 DESC;

-- Q7. Retrieve the top 5 tracks with highest energy values -- 
SELECT track, MAX(energy) AS avgEn FROM spotify 
GROUP BY track
ORDER BY avgEn DESC LIMIT 5;

-- Q8. List all tracks along with their views and likes where official_video=True --

SELECT
    track,
    SUM(views) AS totalViews,
    SUM(likes) AS totalLikes
FROM spotify
WHERE official_video = TRUE 
GROUP BY track
ORDER BY 2 DESC LIMIT 5;

-- Q9. For each album, calculate the total views of all assoiciated tracks --
SELECT album, track, SUM(views) FROM SPOTIFY
GROUP BY 1, 2 ORDER BY 3 DESC;

-- Q10. Retrieve the track names that have been streamed on Spotify more than Youtube
SELECT track, SUM(views) AS youtube_views, SUM(streams) AS spotify_streams
FROM spotify GROUP BY 1
HAVING SUM(streams)>SUM(views);

SELECT * FROM
(SELECT 
	track,
	COALESCE(SUM(CASE WHEN most_played_on='Youtube' THEN streams END),0) AS stream_on_youtube,
    COALESCE(SUM(CASE WHEN most_played_on='Spotify' THEN streams END),0) AS stream_on_spotify
 FROM spotify
 GROUP BY 1
 ) AS t1
 
 WHERE 
	stream_on_spotify > stream_on_youtube
    AND
    stream_on_youtube <>0;
    
-- Tough level --
-- Q.11 Find top 3 most viewed tracks for each artist using window funtion --

WITH track_views AS (
	SELECT artist, track, MAX(views) AS total_views
    FROM spotify GROUP BY artist, track
),
ranked_track AS (
		SELECT artist, track, total_views, 
        RANK() OVER(PARTITION BY artist ORDER BY total_views DESC)AS artist_rank
	FROM track_views
)
SELECT * FROM ranked_track WHERE artist_rank <=3
ORDER BY artist, artist_rank;

-- OR --

WITH ranking_Artist AS(
SELECT artist, track, SUM(views) as total_view,
	DENSE_RANK() OVER(PARTITION BY artist ORDER BY SUM(views) DESC) AS rank_view
FROM spotify 
GROUP BY 1,2
ORDER BY 1,3 DESC
)
SELECT * FROM ranking_Artist WHERE rank_view<=3 ;

-- Q.12. Write a query to find tracks where the liveness score is above the average
SELECT * FROM spotify 
	WHERE liveness > (SELECT AVG(liveness) FROM spotify);
    
-- Q.13. Use a WITH clause to calculate the difference between
-- highest and lowest energy values for tracks in each album.
WITH track_select AS
(
	SELECT album, energy 
    FROM spotify 
)
SELECT album, MAX(energy)-MIN(energy) AS diff FROM track_select
GROUP BY album; 




