# Spotify Data Analysis Using SQL

![Spotify Logo](spotify-logo.webp)

## Overview

This project explores a Spotify tracks dataset using **MySQL**. The
analysis uses SQL queries to examine track performance, artist and album
information, audio features, engagement metrics, and platform-level
streaming patterns.

The project progresses from exploratory data analysis (EDA) and basic
filtering to aggregation, conditional logic, Common Table Expressions
(CTEs), and window functions.

## Objectives

-   Explore the structure and size of the Spotify dataset.
-   Analyse artists, albums, album types, and track durations.
-   Identify tracks with high streaming numbers and audio-feature
    values.
-   Compare track performance across Spotify and YouTube.
-   Calculate album-level engagement and audio-feature metrics.
-   Use window functions to rank tracks within each artist.

## Dataset

The project uses a cleaned Spotify dataset containing track metadata,
audio features, YouTube engagement metrics, licensing information, and
streaming data.

**Dataset fields include:**

-   Track and album details: `artist`, `track`, `album`, `album_type`,
    `title`
-   Audio features: `danceability`, `energy`, `loudness`, `speechiness`,
    `acousticness`, `instrumentalness`, `liveness`, `valence`, `tempo`
-   Duration: `duration_min`
-   YouTube metrics: `channel_us`, `views`, `likes`, `comments`
-   Other attributes: `licensed`, `official_video`, `streams`,
    `energy_liveness`, `most_played_on`

> Add the original dataset source link here if you want to credit the
> dataset provider.

## Database and Table Schema

The project was created in MySQL using the `sql_projectp3` database.

``` sql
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
```

The CSV was imported using `LOAD DATA LOCAL INFILE`. During import, the
text values `true` and `false` for the Boolean fields were converted to
`1` and `0`, respectively. MySQL stores `BOOLEAN` values using the
`TINYINT(1)` representation, so conditions can be written as
`licensed = TRUE` or `official_video = TRUE`.

## Data Preparation

During the initial exploration, tracks with a duration of zero minutes
were identified and removed from the working table.

``` sql
SELECT *
FROM spotify
WHERE duration_min = 0;

DELETE FROM spotify
WHERE duration_min = 0;
```

This cleaning step removes records with an invalid or unusable duration
value from the subsequent analysis.

## Exploratory Data Analysis (EDA)

### 1. Check the Total Number of Records

``` sql
SELECT COUNT(*)
FROM spotify;
```

**Objective:** Find the total number of rows in the dataset.

### 2. Count the Number of Artists

``` sql
SELECT COUNT(DISTINCT artist)
FROM spotify;
```

**Objective:** Find how many unique artists are represented in the
dataset.

### 3. Count the Number of Albums

``` sql
SELECT COUNT(DISTINCT album)
FROM spotify;
```

**Objective:** Find the number of unique albums.

### 4. Identify the Different Album Types

``` sql
SELECT DISTINCT album_type
FROM spotify;
```

**Objective:** Explore the different album categories present in the
dataset.

### 5. Explore Track Duration

``` sql
SELECT MAX(duration_min) AS maximum_duration
FROM spotify;

SELECT MIN(duration_min) AS minimum_duration
FROM spotify;

SELECT MIN(duration_min) AS minimum_nonzero_duration
FROM spotify
WHERE duration_min <> 0;
```

**Objective:** Examine the maximum and minimum track durations and
identify the minimum duration excluding zero values.

## Business Problems and SQL Solutions

### 1. Retrieve Tracks with More Than 1 Billion Streams

``` sql
SELECT *
FROM spotify
WHERE streams > 1000000000;
```

**Objective:** Identify tracks that have accumulated more than one
billion streams.

### 2. List Albums Along with Their Respective Artists

``` sql
SELECT DISTINCT
    album,
    artist
FROM spotify
ORDER BY album;
```

**Objective:** Retrieve unique album-and-artist combinations.

### 3. Calculate Total Comments for Licensed Tracks

``` sql
SELECT SUM(comments) AS total_comments
FROM spotify
WHERE licensed = TRUE;
```

**Objective:** Calculate the total number of comments associated with
licensed tracks.

### 4. Find Tracks That Belong to a Single

``` sql
SELECT track
FROM spotify
WHERE album_type = 'single';
```

**Objective:** Retrieve track names whose album type is classified as
`single`.

### 5. Count the Number of Tracks by Each Artist

``` sql
SELECT
    artist,
    COUNT(DISTINCT track) AS total_tracks
FROM spotify
GROUP BY artist
ORDER BY total_tracks DESC;
```

**Objective:** Count the distinct tracks associated with each artist and
sort artists by their track count.

### 6. Calculate the Average Danceability of Tracks in Each Album

``` sql
SELECT
    album,
    AVG(danceability) AS average_danceability
FROM spotify
GROUP BY album
ORDER BY average_danceability DESC;
```

**Objective:** Compare albums based on the average danceability of their
tracks.

### 7. Retrieve the Top 5 Tracks with the Highest Energy Values

``` sql
SELECT
    artist,
    track,
    MAX(energy) AS energy_value
FROM spotify
GROUP BY artist, track
ORDER BY energy_value DESC
LIMIT 5;
```

**Objective:** Identify five artist-track combinations with the highest
recorded energy values.

### 8. List Tracks with Their Views and Likes Where the Official Video Is Available

``` sql
SELECT
    artist,
    track,
    SUM(views) AS total_views,
    SUM(likes) AS total_likes
FROM spotify
WHERE official_video = TRUE
GROUP BY artist, track
ORDER BY total_views DESC;
```

**Objective:** Retrieve tracks with official videos and compare their
total views and likes.

### 9. Calculate the Total Views for Each Album

``` sql
SELECT
    album,
    SUM(views) AS total_views
FROM spotify
GROUP BY album
ORDER BY total_views DESC;
```

**Objective:** Calculate the combined views of tracks associated with
each album.

### 10. Find Tracks with More Streams on Spotify Than on YouTube

``` sql
SELECT *
FROM (
    SELECT
        track,
        COALESCE(
            SUM(CASE
                WHEN most_played_on = 'Youtube' THEN streams
            END), 0
        ) AS stream_on_youtube,
        COALESCE(
            SUM(CASE
                WHEN most_played_on = 'Spotify' THEN streams
            END), 0
        ) AS stream_on_spotify
    FROM spotify
    GROUP BY track
) AS platform_streams
WHERE stream_on_spotify > stream_on_youtube
  AND stream_on_youtube <> 0;
```

**Objective:** Compare the platform-specific stream totals for each
track and return tracks with more Spotify streams than YouTube streams,
excluding tracks with no YouTube stream value.

**Concepts used:** - `CASE WHEN` selects the stream value only for the
specified platform. - `SUM()` adds the selected values. - `COALESCE()`
replaces a `NULL` result with `0`. - A subquery makes the calculated
platform totals available to the outer `WHERE` clause.

### 11. Find the Top 3 Most-Viewed Tracks for Each Artist Using Window Functions

``` sql
WITH track_views AS (
    SELECT
        artist,
        track,
        MAX(views) AS total_views
    FROM spotify
    GROUP BY artist, track
),
ranked_tracks AS (
    SELECT
        artist,
        track,
        total_views,
        RANK() OVER (
            PARTITION BY artist
            ORDER BY total_views DESC
        ) AS artist_rank
    FROM track_views
)
SELECT *
FROM ranked_tracks
WHERE artist_rank <= 3
ORDER BY artist, artist_rank;
```

**Objective:** Rank tracks by views separately for each artist and
retrieve the top three ranks.

**Concepts used:** - A CTE (`WITH`) creates a named intermediate
result. - `GROUP BY artist, track` produces one row for each
artist-track combination. - `MAX(views)` retains the view value when
repeated records for the same artist-track combination contain the same
view count. - `RANK()` assigns ranks based on views. -
`PARTITION BY artist` restarts the ranking for each artist.

**Note:** `RANK() <= 3` can return more than three tracks for an artist
when there are ties. Use `ROW_NUMBER()` instead if exactly three rows
per artist are required.

### 12. Find Tracks with a Liveness Score Above the Overall Average

``` sql
SELECT *
FROM spotify
WHERE liveness > (
    SELECT AVG(liveness)
    FROM spotify
);
```

**Objective:** Retrieve tracks whose liveness score is higher than the
average liveness score across the dataset.

### 13. Calculate the Difference Between the Highest and Lowest Energy Values for Each Album Using a CTE

``` sql
WITH track_select AS (
    SELECT
        album,
        energy
    FROM spotify
)
SELECT
    album,
    MAX(energy) - MIN(energy) AS energy_difference
FROM track_select
GROUP BY album;
```

**Objective:** Calculate the range of energy values within each album by
subtracting its minimum energy from its maximum energy.

## SQL Concepts Practised

This project provided practical experience with:

-   Data exploration using `COUNT()`, `DISTINCT`, `MIN()`, and `MAX()`
-   Filtering with `WHERE`
-   Aggregation using `SUM()` and `AVG()`
-   Grouping with `GROUP BY`
-   Sorting with `ORDER BY`
-   Conditional logic using `CASE WHEN`
-   Handling missing aggregate results with `COALESCE()`
-   Subqueries
-   Common Table Expressions (CTEs) using `WITH`
-   Window functions such as `RANK()` and `DENSE_RANK()`
-   Partitioning data using `PARTITION BY`

## Key Takeaways

-   SQL aggregation makes it possible to summarise track and album
    performance.
-   Conditional aggregation can calculate platform-specific metrics from
    a single table.
-   CTEs help organise multi-step analysis into readable query stages.
-   Window functions allow tracks to be ranked within individual artist
    groups without collapsing the ranked rows into a single aggregate
    row.

## Author

**Soumyadip Mukherjee**

This project is part of my SQL and data-analysis portfolio,
demonstrating practical skills in data exploration, aggregation,
subqueries, CTEs, and window functions.

Feedback and suggestions are welcome!

Also you can connect with me through Linkedin : 
linkedin.com/in/soumyadip-mukherjee18
