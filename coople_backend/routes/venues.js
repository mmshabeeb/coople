const express = require('express');
const router = express.Router();
const { query, getOne } = require('../db');

// GET /api/v1/venues - List all verified anchor venues
router.get('/', (req, res) => {
  try {
    const venues = query(`
      SELECT 
        id, name, category, address, 
        latitude, longitude, geofence_radius_m as geofenceRadiusM,
        ble_beacon_uuid as bleBeaconUuid, ble_major as bleMajor, ble_minor as bleMinor,
        is_active as isActive
      FROM venues
      WHERE is_active = 1
      ORDER BY name ASC
    `);
    res.json({ success: true, count: venues.length, data: venues });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// GET /api/v1/venues/:id
router.get('/:id', (req, res) => {
  try {
    const venue = getOne(`
      SELECT 
        id, name, category, address, 
        latitude, longitude, geofence_radius_m as geofenceRadiusM,
        ble_beacon_uuid as bleBeaconUuid, ble_major as bleMajor, ble_minor as bleMinor,
        is_active as isActive
      FROM venues
      WHERE id = ?
    `, req.params.id);

    if (!venue) {
      return res.status(404).json({ success: false, error: 'Venue not found' });
    }
    res.json({ success: true, data: venue });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

module.exports = router;
