
const express = require('express');
const mysql = require('mysql2');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Connect to your MySQL database
const db = mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'whale_tracker',
    port: process.env.DB_PORT || 3306
});

db.connect((err) => {
    if (err) {
        console.error('Error connecting to MySQL database:', err.message);
    } else {
        console.log('Connected to the MySQL database.');
    }
});

app.use(express.static(path.join(__dirname, 'public')));

// 1. API endpoint for Species & Threat Levels
app.get('/api/species', (req, res) => {
    db.query(
        'SELECT species_name, threat_level FROM species_name',
        (err, results) => {
            if (err) {
                console.error(err);
                return res.status(500).json({ error: 'Database query failed' });
            }

            res.json({ data: results });
        }
    );
});

// 2. API endpoint for Tracking Stations & Regions
app.get('/api/locations', (req, res) => {
    db.query(
        'SELECT location, region FROM locations',
        (err, results) => {
            if (err) {
                console.error(err);
                return res.status(500).json({ error: 'Database query failed' });
            }

            res.json({ data: results });
        }
    );
});

// 3. API endpoint for Active Whale Telemetry
app.get('/api/whales', (req, res) => {
    const query = `
        SELECT
            w.whale_id,
            w.whale_name,
            sp.species_name AS species,
            w.last_location,
            l.region,
            latest.sighting_date AS sighted_date,
            latest.sighting_location
        FROM whales w
        JOIN species_name sp
            ON w.species_name = sp.species_name
        LEFT JOIN locations l
            ON w.last_location = l.location
        LEFT JOIN (
            SELECT s1.whale_id,
                   s1.sighting_date,
                   s1.location AS sighting_location
            FROM sightings s1
            JOIN (
                SELECT whale_id, MAX(sighting_date) AS latest_date
                FROM sightings
                GROUP BY whale_id
            ) s2
                ON s1.whale_id = s2.whale_id
                AND s1.sighting_date = s2.latest_date
        ) latest
            ON w.whale_id = latest.whale_id
        ORDER BY w.whale_name;
    `;

    db.query(query, (err, results) => {
        if (err) {
            console.error(err);
            return res.status(500).json({ error: 'Database query failed' });
        }

        res.json({ data: results });
    });
});

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
