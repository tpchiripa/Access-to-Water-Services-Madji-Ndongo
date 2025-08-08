USE md_water_services;

-- Join visits with location
SELECT 
    v.location_id,
    l.province_name,
    l.town_name,
    v.source_id,
    v.visit_count
FROM visits AS v
JOIN location AS l
    ON v.location_id = l.location_id;

-- Join visits with location and water source
SELECT 
    v.location_id,
    l.province_name,
    l.town_name,
    ws.type_of_water_source,
    ws.number_of_people_served,
    v.visit_count
FROM visits AS v
JOIN location AS l
    ON v.location_id = l.location_id
JOIN water_source AS ws
    ON v.source_id = ws.source_id;

-- Filter by specific location
SELECT 
    v.location_id,
    l.province_name,
    l.town_name,
    ws.type_of_water_source,
    ws.number_of_people_served,
    v.visit_count
FROM visits AS v
JOIN location AS l
    ON v.location_id = l.location_id
JOIN water_source AS ws
    ON v.source_id = ws.source_id
WHERE v.location_id = 'AkHa00103';

-- Filter visits with count = 1 (remove duplicates)
SELECT 
    v.location_id,
    l.province_name,
    l.town_name,
    ws.type_of_water_source,
    ws.number_of_people_served,
    v.visit_count
FROM visits AS v
JOIN location AS l
    ON v.location_id = l.location_id
JOIN water_source AS ws
    ON v.source_id = ws.source_id
WHERE v.visit_count = 1;

-- Summary by location and water source, single visits only
SELECT 
    l.province_name,
    l.town_name,
    l.location_type,
    ws.type_of_water_source,
    ws.number_of_people_served,
    v.time_in_queue
FROM visits AS v
JOIN location AS l
    ON v.location_id = l.location_id
JOIN water_source AS ws
    ON v.source_id = ws.source_id
WHERE v.visit_count = 1;

-- Combine key tables for simplified analysis
SELECT
    ws.type_of_water_source,
    l.town_name,
    l.province_name,
    l.location_type,
    ws.number_of_people_served,
    v.time_in_queue,
    wp.results
FROM visits AS v
LEFT JOIN well_pollution AS wp
    ON wp.source_id = v.source_id
INNER JOIN location AS l
    ON l.location_id = v.location_id
INNER JOIN water_source AS ws
    ON ws.source_id = v.source_id
WHERE v.visit_count = 1;

-- Create combined view for analysis
CREATE VIEW combined_analysis_table AS
SELECT
    ws.type_of_water_source AS source_type,
    l.town_name,
    l.province_name,
    l.location_type,
    ws.number_of_people_served AS people_served,
    v.time_in_queue,
    wp.results
FROM visits AS v
LEFT JOIN well_pollution AS wp
    ON wp.source_id = v.source_id
INNER JOIN location AS l
    ON l.location_id = v.location_id
INNER JOIN water_source AS ws
    ON ws.source_id = v.source_id
WHERE v.visit_count = 1;

-- % of people served by water source type per province
WITH province_totals AS (
    SELECT province_name, SUM(people_served) AS total_ppl_serv
    FROM combined_analysis_table
    GROUP BY province_name
)
SELECT
    ct.province_name,
    ROUND(SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv, 0) AS river,
    ROUND(SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv, 0) AS shared_tap,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv, 0) AS tap_in_home,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv, 0) AS tap_in_home_broken,
    ROUND(SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv, 0) AS well
FROM combined_analysis_table AS ct
JOIN province_totals AS pt
    ON ct.province_name = pt.province_name
GROUP BY ct.province_name
ORDER BY ct.province_name;

-- Total people served per province
WITH province_totals AS (
    SELECT province_name, SUM(people_served) AS total_ppl_serv
    FROM combined_analysis_table
    GROUP BY province_name
)
SELECT * FROM province_totals;

-- % of people served per town (grouped by province/town)
WITH town_totals AS (
    SELECT province_name, town_name, SUM(people_served) AS total_ppl_serv
    FROM combined_analysis_table
    GROUP BY province_name, town_name
)
SELECT
    ct.province_name,
    ct.town_name,
    ROUND(SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS river,
    ROUND(SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS shared_tap,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS tap_in_home,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS tap_in_home_broken,
    ROUND(SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS well
FROM combined_analysis_table AS ct
JOIN town_totals AS tt
    ON ct.province_name = tt.province_name AND ct.town_name = tt.town_name
GROUP BY ct.province_name, ct.town_name
ORDER BY ct.town_name;

-- Temp table for aggregated water access data by town
CREATE TEMPORARY TABLE town_aggregated_water_access AS
WITH town_totals AS (
    SELECT province_name, town_name, SUM(people_served) AS total_ppl_serv
    FROM combined_analysis_table
    GROUP BY province_name, town_name
)
SELECT
    ct.province_name,
    ct.town_name,
    ROUND(SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS river,
    ROUND(SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS shared_tap,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS tap_in_home,
    ROUND(SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS tap_in_home_broken,
    ROUND(SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv, 0) AS well
FROM combined_analysis_table AS ct
JOIN town_totals AS tt
    ON ct.province_name = tt.province_name AND ct.town_name = tt.town_name
GROUP BY ct.province_name, ct.town_name
ORDER BY ct.town_name;

SELECT * FROM town_aggregated_water_access;

-- % of broken taps out of all taps per town
SELECT
    province_name,
    town_name,
    ROUND(tap_in_home_broken / (tap_in_home_broken + tap_in_home) * 100, 0) AS pct_broken_taps
FROM town_aggregated_water_access;

-- Create table for tracking repair/upgrade projects
CREATE TABLE Project_progress (
    Project_id SERIAL PRIMARY KEY,
    source_id VARCHAR(20) NOT NULL 
        REFERENCES water_source(source_id) ON DELETE CASCADE ON UPDATE CASCADE,
    Address VARCHAR(50),
    Town VARCHAR(30),
    Province VARCHAR(30),
    Source_type VARCHAR(50),
    Improvement VARCHAR(50),
    Source_status VARCHAR(50) DEFAULT 'Backlog'
        CHECK (Source_status IN ('Backlog', 'In progress', 'Complete')),
    Date_of_completion DATE,
    Comments TEXT
);

-- Query for water sources with contamination or poor service
SELECT
    l.address,
    l.town_name,
    l.province_name,
    ws.source_id,
    ws.type_of_water_source,
    wp.results,
    v.time_in_queue
FROM water_source AS ws
LEFT JOIN well_pollution AS wp
    ON ws.source_id = wp.source_id
INNER JOIN visits AS v
    ON ws.source_id = v.source_id
INNER JOIN location AS l
    ON l.location_id = v.location_id
WHERE v.visit_count = 1
    AND (
        wp.results != 'Clean'
        OR ws.type_of_water_source IN ('tap_in_home_broken', 'river')
        OR (ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
    );

-- Add recommendations based on contamination/source type
SELECT
    l.address,
    l.town_name,
    l.province_name,
    ws.source_id,
    ws.type_of_water_source,
    wp.results,
    v.time_in_queue,
    CASE
        WHEN ws.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install UV filter'
        WHEN ws.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
        WHEN ws.type_of_water_source = 'river' THEN 'Drill well'
        WHEN ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
        WHEN ws.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
        ELSE NULL
    END AS Improvement
FROM water_source AS ws
LEFT JOIN well_pollution AS wp
    ON ws.source_id = wp.source_id
INNER JOIN visits AS v
    ON ws.source_id = v.source_id
INNER JOIN location AS l
    ON l.location_id = v.location_id
WHERE v.visit_count = 1
    AND (
        wp.results != 'Clean'
        OR ws.type_of_water_source IN ('tap_in_home_broken', 'river')
        OR (ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
    );

-- Insert recommendations into project progress table
INSERT INTO Project_progress (
    Address, Town, Province, source_id, Source_type, Improvement
)
SELECT
    l.address,
    l.town_name,
    l.province_name,
    ws.source_id,
    ws.type_of_water_source,
    CASE
        WHEN ws.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install UV filter'
        WHEN ws.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
        WHEN ws.type_of_water_source = 'river' THEN 'Drill well'
        WHEN ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
        WHEN ws.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
        ELSE NULL
    END AS Improvement
FROM water_source AS ws
LEFT JOIN well_pollution AS wp
    ON ws.source_id = wp.source_id
INNER JOIN visits AS v
    ON ws.source_id = v.source_id
INNER JOIN location AS l
    ON l.location_id = v.location_id
WHERE v.visit_count = 1
    AND (
        wp.results != 'Clean'
        OR ws.type_of_water_source IN ('tap_in_home_broken', 'river')
        OR (ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
    );
