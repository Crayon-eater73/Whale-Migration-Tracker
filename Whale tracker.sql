
CREATE DATABASE IF NOT EXISTS whale_tracker;
USE whale_tracker;

-- so I can run it mutiple times and not comment it out cause its annoying

-- species
CREATE TABLE IF NOT EXISTS species_name (
    species_name VARCHAR(100) PRIMARY KEY,
    threat_level VARCHAR(50) NOT NULL
);

INSERT INTO species_name (species_name, threat_level)
VALUES
('North Atlantic right whale (Eubalaena glacialis)', 'Critically endangered'),
('Humpback whale (Megaptera novaeangliae)', 'Endangered'),
('Blue whale', 'Endangered'),
('Fin whale (Balaenoptera physalus)', 'Vulnerable'),
('Common minke whale (Balaenoptera acutorostrata)', 'Vulnerable'),
('Sei whale (Balaenoptera borealis)', 'Least Concern'),
('Sperm whale (Physeter macrocephalus)', 'Least Concern'),
('Cuviers beaked whale (Ziphius cavirostris)', 'Least Concern'),
('Beluga whale (Delphinapterus leucas)', 'Least Concern'),
('Orca / Killer whale (Orcinus orca)', 'Varies by population'),
('Southern right whale', 'Least Concern')
ON DUPLICATE KEY UPDATE
    threat_level = VALUES(threat_level);

-- locations
CREATE TABLE IF NOT EXISTS locations (
    location VARCHAR(50) PRIMARY KEY,
    region VARCHAR(100) NOT NULL
);

INSERT INTO locations (location, region)
VALUES
('Gulf of St. Lawrence', 'Canada'),
('Cape Cod Bay', 'USA'),
('Stellwagen Bank', 'Gulf of Maine, USA'),
('South Shore Bermuda', 'North Atlantic Pelagic'),
('Emerald Basin', 'Scotian Shelf, Canada'),
('Bay of Fundy', 'Canada'),
('Faial Island', 'Mid-Atlantic Ridge / Azores'),
('Tadoussac', 'St. Lawrence Estuary, Canada'),
('Tarifa', 'Strait of Gibraltar / NE Atlantic'),
('Peninsula Valdes', 'South Atlantic, Patagonia')
ON DUPLICATE KEY UPDATE
    region = VALUES(region);

-- whales
CREATE TABLE IF NOT EXISTS whales (
    whale_id VARCHAR(20) PRIMARY KEY,
    whale_name VARCHAR(50) NOT NULL,
    species_name VARCHAR(100) NOT NULL,
    last_location VARCHAR(50),

    FOREIGN KEY (species_name)
        REFERENCES species_name(species_name),

    FOREIGN KEY (last_location)
        REFERENCES locations(location)
);

INSERT INTO whales
(whale_id, whale_name, species_name, last_location)
VALUES
('NARW-4191', 'Dolly', 'North Atlantic right whale (Eubalaena glacialis)', 'Gulf of St. Lawrence'),
('NARW-5299', 'Nibbles', 'North Atlantic right whale (Eubalaena glacialis)', 'Cape Cod Bay'),
('NAHWC-1084', 'Salt', 'Humpback whale (Megaptera novaeangliae)', 'Stellwagen Bank'),
('BMD-0002', 'Candle', 'Humpback whale (Megaptera novaeangliae)', 'South Shore Bermuda'),
('NEFSC-B0412', 'Cobalt', 'Blue whale', 'Emerald Basin'),
('CCS-F0921', 'Streak', 'Fin whale (Balaenoptera physalus)', 'Bay of Fundy'),
('SEAMAP-S308', 'Vesper', 'Sperm whale (Physeter macrocephalus)', 'Faial Island'),
('GREMM-DL144', 'Blanche', 'Beluga whale (Delphinapterus leucas)', 'Tadoussac'),
('GIB-OO019', 'Matriarch', 'Orca / Killer whale (Orcinus orca)', 'Tarifa'),
('SRW-PV774', 'Penelope', 'Southern right whale', 'Peninsula Valdes')
ON DUPLICATE KEY UPDATE
    whale_name = VALUES(whale_name),
    species_name = VALUES(species_name),
    last_location = VALUES(last_location);

-- sightings
CREATE TABLE IF NOT EXISTS sightings (
    sighting_id INT PRIMARY KEY AUTO_INCREMENT,
    sighting_date DATE NOT NULL,
    whale_id VARCHAR(20) NOT NULL,
    location VARCHAR(50) NOT NULL,

    FOREIGN KEY (whale_id)
        REFERENCES whales(whale_id),

    FOREIGN KEY (location)
        REFERENCES locations(location)
);

INSERT INTO sightings
(sighting_date, whale_id, location)
SELECT sample.sighting_date, sample.whale_id, sample.location
FROM (
    SELECT DATE('2026-09-14') AS sighting_date, 'NARW-4191' AS whale_id, 'Gulf of St. Lawrence' AS location
    UNION ALL SELECT '2026-04-22', 'NARW-5299', 'Cape Cod Bay'
    UNION ALL SELECT '2026-10-08', 'NAHWC-1084', 'Stellwagen Bank'
    UNION ALL SELECT '2026-03-30', 'BMD-0002', 'South Shore Bermuda'
    UNION ALL SELECT '2026-08-19', 'NEFSC-B0412', 'Emerald Basin'
    UNION ALL SELECT '2026-09-27', 'CCS-F0921', 'Bay of Fundy'
    UNION ALL SELECT '2026-07-11', 'SEAMAP-S308', 'Faial Island'
    UNION ALL SELECT '2026-10-19', 'GREMM-DL144', 'Tadoussac'
    UNION ALL SELECT '2026-08-03', 'GIB-OO019', 'Tarifa'
    UNION ALL SELECT '2026-10-25', 'SRW-PV774', 'Peninsula Valdes'
) AS sample
WHERE NOT EXISTS (
    SELECT 1
    FROM sightings existing
    WHERE existing.sighting_date = sample.sighting_date
      AND existing.whale_id = sample.whale_id
      AND existing.location = sample.location
);

SELECT * FROM species_name;
SELECT * FROM locations;
SELECT * FROM whales;
SELECT * FROM sightings;
SHOW TABLES;

-- connected whale tracking
SELECT
    w.whale_id AS `Whale ID`,
    w.whale_name AS `Whale Name`,
    s.species_name AS `Species`,
    l.location AS `Last Location`,
    l.region AS `Region`,
    COUNT(si.sighting_id) AS `Total Sightings`
FROM whales w
JOIN species_name s
    ON w.species_name = s.species_name
JOIN locations l
    ON w.last_location = l.location
LEFT JOIN sightings si
    ON w.whale_id = si.whale_id
GROUP BY
    w.whale_id,
    w.whale_name,
    s.species_name,
    l.location,
    l.region
ORDER BY w.whale_name;

-- recent sightings
SELECT
    si.sighting_date AS `Date`,
    w.whale_id AS `Whale ID`,
    w.whale_name AS `Whale Name`,
    s.species_name AS `Species`,
    l.location AS `Location`,
    l.region AS `Region`
FROM sightings si
JOIN whales w
    ON si.whale_id = w.whale_id
JOIN species_name s
    ON w.species_name = s.species_name
JOIN locations l
    ON si.location = l.location
ORDER BY si.sighting_date DESC
LIMIT 10;
