# Movie Recommendation & Rating Analysis System

This project builds a recommendation-ready SQL database for a streaming platform use case.

It stores user activity and ratings, then runs analysis queries to support:
- top-rated movie discovery,
- genre popularity tracking,
- similar-user based recommendations,
- user behavior analysis,
- trending movie detection.

## Problem Statement

Streaming platforms rely heavily on user data to recommend content.  
This database system manages and analyzes movie ratings and watch behavior.

## Objectives

- Store user ratings and movie data.
- Generate recommendations based on user similarity patterns.
- Analyze viewing behavior and content trends.

## Database Tables

- `Users (user_id, name, age)`
- `Movies (movie_id, title, genre)`
- `Ratings (user_id, movie_id, rating)`
- `Watch_History (user_id, movie_id, watch_date)`

## Project File

- `movie_recommendation_system.sql`  
  Contains:
  - table creation,
  - constraints and indexes,
  - dummy data inserts,
  - all analytical/recommendation queries.

## How To Run

1. Open your SQL client (for example: pgAdmin, DBeaver, or psql).
2. Create/select a database.
3. Open and execute `movie_recommendation_system.sql`.
4. Review each query result section under:
   - Top-rated movies
   - Most popular genres
   - Similar-user recommendations
   - User behavior patterns
   - Trending movies

## Notes

- The script is written in PostgreSQL-style SQL.
- `DROP TABLE IF EXISTS` statements are included, so rerunning the script resets the dataset.
- Recommendation query uses a target user in a CTE:
  - Change `SELECT 1 AS user_id` to another user ID to generate recommendations for that user.

## Expected Outcome

A recommendation-ready relational database that mimics basic streaming platform logic using dummy data and practical analytics queries.
