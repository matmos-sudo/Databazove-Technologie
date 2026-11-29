\set ON_ERROR_STOP ON

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_users(
    user_id INT NOT NULL UNIQUE,
    gender CHAR(1) NOT NULL CHECK (gender IN ('M','F')),
    zip_code VARCHAR(10),
    age_group VARCHAR(20),
    occupation VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS gold.dim_movie(
    movie_id INT NOT NULL UNIQUE,
    title VARCHAR(200),
    release_year INT,
    genre_name VARCHAR(200) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_date(
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_time(
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL UNIQUE,
    hour INT NOT NULL,
    minute INT NOT NULL,
    second INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

--tabulka faktov ratings

CREATE TABLE IF NOT EXISTS gold.fact_rating(
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL REFERENCES gold.dim_users(user_id),
    movie_id INT NOT NULL REFERENCES gold.dim_movie(movie_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    time_id INT NOT NULL REFERENCES gold.dim_time(time_id),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 1 AND 5),
    rating_count INT NOT NULL, --pocet vset hod
    rating_perc INT NOT NULL --hod v perc
);

CREATE INDEX IF NOT EXISTS idx_fact_rating_user_id ON gold.fact_rating(user_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_movie_id ON gold.fact_rating(movie_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_date_id ON gold.fact_rating(date_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_time_id ON gold.fact_rating(time_id);


BEGIN;

TRUNCATE gold.fact_rating,
gold.dim_users,
gold.dim_movie,
gold.dim_date,
gold.dim_time; ----RESTART INDENTITY in case OF AUTO increment

INSERT INTO
    gold.dim_users(
        user_id,
        gender,
        zip_code,
        age_group,
        occupation
    )
SELECT
    u.user_id,
    u.gender,
    u.zip_code,
    a.age_group_name,
    o.occupation_name
FROM silver.stg_users u
LEFT JOIN silver.stg_age_group a
    ON u.age = a.movie_id
LEFT JOIN silver.str_occupations o
    ON u.occupation_id = o.occupations_id;

INSERT INTO
    gold.dim_movie(
        movie_id,
        title,
        release_year,
        genre_name
    )
SELECT
    m.movie_id,
    m.movie_title,
    m.release_year::INT,
    COALESCE(STRING_AGG(g.genres_name, ', ' ORDER BY g.genres_name), 'Unknown')
FROM silver.stg_movies m
LEFT JOIN silver.stg_genres_movies gm
    ON m.movie_id = gm.movie_id
LEFT JOIN silver.stg_genres g
    ON gm.genre_id = g.genres_id
GROUP BY m.movie_id, m.movie_title, m.release_year;

INSERT INTO
    gold.dim_date(
        date_id,
        rated_at,
        day,
        month,
        year,
        day_of_week,
        day_name,
        week,
        month_name,
        quarter
    )
SELECT
    TO_CHAR(d.rated_at, 'YYYYMMDD')::INT AS date_id,
    d.rated_at,
    EXTRACT(DAY FROM d.rated_at)::INT AS day,
    EXTRACT(MONTH FROM d.rated_at)::INT AS month,
    EXTRACT(YEAR FROM d.rated_at)::INT AS year,
    EXTRACT(ISODOW FROM d.rated_at)::INT AS day_of_week,
    TO_CHAR(d.rated_at, 'FMDay') AS day_name,
    EXTRACT(WEEK FROM d.rated_at)::INT AS week,
    TO_CHAR(d.rated_at, 'FMMonth') AS month_name,
    EXTRACT(QUARTER FROM d.rated_at)::INT AS quarter
FROM (
    SELECT DISTINCT (rated_at::TIMESTAMP)::DATE AS rated_at
    FROM silver.stg_ratings
) d
ORDER BY d.rated_at;

INSERT INTO
    gold.dim_time(
        time_id,
        rated_time,
        hour,
        minute,
        second,
        time_of_day
    )
SELECT
    (
        EXTRACT(HOUR FROM t.rated_time)::INT * 10000
        + EXTRACT(MINUTE FROM t.rated_time)::INT * 100
        + EXTRACT(SECOND FROM t.rated_time)::INT
    ) AS time_id,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT AS hour,
    EXTRACT(MINUTE FROM t.rated_time)::INT AS minute,
    EXTRACT(SECOND FROM t.rated_time)::INT AS second,
    CASE
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 0 AND 5 THEN 'Night'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_of_day
FROM (
    SELECT DISTINCT (rated_at::TIMESTAMP)::TIME AS rated_time
    FROM silver.stg_ratings
) t
ORDER BY t.rated_time;

INSERT INTO
    gold.fact_rating(
        rating_id,
        user_id,
        movie_id,
        date_id,
        time_id,
        rating,
        rating_count,
        rating_perc
    )
SELECT
    r.ratings_id,
    u.user_id,
    m.movie_id,
    d.date_id,
    t.time_id,
    r.rating::NUMERIC(2,1),
    1 AS rating_count,
    ROUND((r.rating / 5.0) * 100)::INT AS rating_perc
FROM silver.stg_ratings r
JOIN gold.dim_users u
    ON u.user_id = r.user_id
JOIN gold.dim_movie m
    ON m.movie_id = r.movie_id
JOIN gold.dim_date d
    ON d.rated_at = (r.rated_at::TIMESTAMP)::DATE
JOIN gold.dim_time t
    ON t.rated_time = (r.rated_at::TIMESTAMP)::TIME;

COMMIT;