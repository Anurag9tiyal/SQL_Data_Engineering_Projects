-- .read Lessons/dml_dql.sql

USE data_jobs; -- we have  used the USE jobs_mart command in this script but you can't drop the current database thats why you need to use a different database first before dropping jobs_mart
DROP DATABASE IF EXISTS jobs_mart;

CREATE DATABASE IF NOT EXISTS jobs_mart;
-- SHOW DATABASES;


USE jobs_mart;
CREATE SCHEMA IF NOT EXISTS staging;

-- SELECT 
--     catalog_name,
--     schema_name,
--     schema_owner
-- FROM information_schema.schemata;

-- DESCRIBE   information_schema.schemata;

CREATE TABLE IF NOT EXISTS staging.preferred_roles(
    role_id INTEGER PRIMARY KEY,
    role_name VARCHAR
);

-- SELECT
--     *
-- FROM information_schema.tables
-- WHERE table_catalog = 'jobs_mart';

INSERT INTO staging.preferred_roles(role_id, role_name)
VALUES
    (1, 'Data Engineer'),
    (2, 'Senior Data Engineer'),
    (3, 'Software Engineer');


SELECT *
FROM staging.preferred_roles;

ALTER TABLE staging.preferred_roles
ADD COLUMN preferred_role BOOLEAN;
-- DROP COLUMN preferred_role;

UPDATE staging.preferred_roles
SET preferred_role = TRUE
WHERE role_id = 1 OR role_id = 2;

UPDATE staging.preferred_roles
SET preferred_role = FALSE
WHERE role_id = 3;

ALTER TABLE staging.preferred_roles
RENAME TO priority_roles;

ALTER TABLE staging.priority_roles
RENAME COLUMN preferred_role TO priority_lvl;

ALTER TABLE staging.priority_roles
ALTER COLUMN priority_lvl TYPE INTEGER;

UPDATE staging.priority_roles
SET priority_lvl = 3
WHERE role_id = 3;

SELECT *
FROM staging.priority_roles;