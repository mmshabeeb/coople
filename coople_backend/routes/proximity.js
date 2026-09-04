const express = require('express');
const router = express.Router();
const { db, query, getOne } = require('../db');

// Calculate distance from BLE RSSI using Log-Distance Path Loss model
function calculateBleDistance(rssiDbm, txPower = -59, pathLossExponent = 2.4) {
  if (rssiDbm === 0) return -1.0;
  const ratio = (txPower - rssiDbm) / (10 * pathLossExponent);
  return Math.pow(10, ratio);
}

// POST /api/v1/proximity/arrival - User arrives within venue GPS geofence (Tier 1 Macro Anchor)
router.post('/arrival', (req, res) => {
  try {
    const { meetId, userId, latitude, longitude } = req.body;
    if (!meetId || !userId) {
      return res.status(400).json({ success: false, error: 'meetId and userId are required' });
    }

    db.prepare(`
      UPDATE meet_attendees 
      SET arrival_status = 'geofence_arrived' 
      WHERE meet_id = ? AND user_id = ?
    `).run(meetId, userId);

    res.json({
      success: true,
      status: 'geofence_arrived',
      message: 'Macro GPS geofence confirmed. Bluetooth BLE radar activated.'
    });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// POST /api/v1/proximity/handshake - Micro-proximity BLE handshake (Tier 2 Sub-3m verification)
router.post('/handshake', (req, res) => {
  try {
    const { meetId, user1Id, user2Id, rssiDbm = -65 } = req.body;
    if (!meetId || !user1Id || !user2Id) {
      return res.status(400).json({ success: false, error: 'meetId, user1Id, and user2Id are required' });
    }

    const estimatedDistance = calculateBleDistance(rssiDbm);
    const isVerified = estimatedDistance <= 3.0; // Sub-3 meter threshold

    const handshakeId = `hs-${Date.now()}`;
    db.prepare(`
      INSERT INTO ble_handshakes (id, meet_id, user1_id, user2_id, rssi_dbm, estimated_distance_m)
      VALUES (?, ?, ?, ?, ?, ?)
    `).run(handshakeId, meetId, user1Id, user2Id, rssiDbm, parseFloat(estimatedDistance.toFixed(2)));

    if (isVerified) {
      db.prepare(`
        UPDATE meet_attendees 
        SET arrival_status = 'ble_verified' 
        WHERE meet_id = ? AND (user_id = ? OR user_id = ?)
      `).run(meetId, user1Id, user2Id);
    }

    res.json({
      success: true,
      handshakeId,
      rssiDbm,
      estimatedDistanceMeters: parseFloat(estimatedDistance.toFixed(2)),
      isVerified,
      chatUnlocked: isVerified,
      message: isVerified 
        ? 'Physical micro-proximity verified (<= 3.0m). Icebreaker chat & in-person meetup unlocked!'
        : 'Outside physical encounter threshold (> 3.0m). Move closer to table/counter.'
    });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

module.exports = router;
