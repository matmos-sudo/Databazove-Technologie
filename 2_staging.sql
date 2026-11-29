CREATE SCHEMA IF NOT EXISTS silver;

CREATE VIEW silver.stg_users AS SELECT
    TRIM(id)::INT AS user_id,
    TRIM(age)::INT AS age,
    UPPER(TRIM(gender)) AS gender,
    TRIM(occupation_id)::INT AS occupation_id,
    TRIM(zip_code) AS zip_code
FROM bronze.users;

CREATE VIEW silver.stg_movies AS SELECT
    TRIM(id)::INT AS movie_id,
    TRIM(title)AS movie_title,
    TRIM(release_year)AS release_year
FROM bronze.movies;

CREATE VIEW silver.stg_genres_movies AS SELECT
    TRIM(id)::INT AS genre_movies_id,
    TRIM(movie_id)::INT AS movie_id,
    TRIM(genre_id)::INT AS genre_id
FROM bronze.genres_movies;

CREATE VIEW silver.stg_age_group AS SELECT
    TRIM(id)::INT AS movie_id,
    TRIM(name)AS age_group_name
FROM bronze.age_group;

CREATE VIEW silver.stg_genres AS SELECT
    TRIM(id)::INT AS genres_id,
    TRIM(name)AS genres_name
FROM bronze.genres;

CREATE VIEW silver.str_occupations AS SELECT
    TRIM(id)::INT AS occupations_id,
    TRIM(name)AS occupation_name
FROM bronze.occupations;

CREATE VIEW silver.stg_ratings AS SELECT
    TRIM(id)::INT as ratings_id,
    TRIM(user_id)::INT as user_id,
    TRIM(movie_id)::INT as movie_id,
    TRIM(rating)::DECIMAL as rating,
    TRIM(rated_at) AS rated_at
FROM bronze.ratings;

SELECT * FROM silver.stg_ratings;