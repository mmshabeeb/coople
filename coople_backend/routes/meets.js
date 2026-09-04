const express = require('express');
const router = express.Router();
const { db, query, getOne, run } = require('../db');

// Helper to compute age from DOB
function computeAge(dob) {
  if (!dob) return 25;
  const diff = Date.now() - new Date(dob).getTime();
  const ageDate = new Date(diff);
  return Math.abs(ageDate.getUTCFullYear() - 1970) || 25;
}

// GET /api/v1/meets - List all meets with venue, attendees, and quota counts
router.get('/', (req, res) => {
  try {
    const meets = query(`
      SELECT 
        m.id, m.creator_id as creatorId, m.title, m.category, m.format,
        m.spot_name as spotName, m.scheduled_at as scheduledAt, m.status,
        m.max_attendees as maxAttendees, m.male_count as maleCount, m.female_count as femaleCount,
        m.notes as purpose,
        v.id as venueId, v.name as venueName, v.address as spotAddress,
        v.latitude, v.longitude
      FROM meets m
      JOIN venues v ON m.venue_id = v.id
      ORDER BY m.scheduled_at ASC
    `);

    // Fetch attendees for all meets
    const attendeesList = query(`
      SELECT 
        ma.meet_id as meetId, ma.user_id as userId, ma.role, ma.arrival_status as arrivalStatus,
        u.display_name as name, u.gender, u.dob,
        (SELECT media_url FROM user_media WHERE user_id = u.id AND is_primary = 1 LIMIT 1) as avatarUrl
      FROM meet_attendees ma
      JOIN users u ON ma.user_id = u.id
    `);

    // Group attendees by meetId
    const attendeeMap = {};
    for (const a of attendeesList) {
      if (!attendeeMap[a.meetId]) attendeeMap[a.meetId] = [];
      attendeeMap[a.meetId].push({
        userId: a.userId,
        name: a.name,
        gender: a.gender.toLowerCase() === 'man' ? 'male' : 'female',
        avatarUrl: a.avatarUrl || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
        isHost: a.role === 'host',
        age: computeAge(a.dob),
        arrivalStatus: a.arrivalStatus
      });
    }

    const formattedMeets = meets.map(m => {
      const attendees = attendeeMap[m.id] || [];
      const host = attendees.find(a => a.isHost) || attendees[0] || {
        userId: m.creatorId,
        name: 'Coople Host',
        gender: 'male',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        isHost: true,
        age: 26
      };

      // Format capacities
      let maleCapacity = 1;
      let femaleCapacity = 1;
      if (m.format === '2m2f') {
        maleCapacity = 2;
        femaleCapacity = 2;
      } else if (m.format === 'equalGroup') {
        maleCapacity = Math.floor(m.maxAttendees / 2);
        femaleCapacity = Math.floor(m.maxAttendees / 2);
      }

      // Map format string to match Flutter enum expectations
      let formatKey = 'oneOnOne';
      if (m.format === '2m2f') formatKey = 'twoMaleTwoFemale';
      if (m.format === 'equalGroup') formatKey = 'equalGroup';

      return {
        id: m.id,
        title: m.title,
        purpose: m.purpose || 'Social meet & authentic encounter',
        category: m.category,
        spotName: m.spotName,
        spotAddress: m.spotAddress,
        distanceKm: 0.8, // Calicut urban radius
        scheduledTime: new Date(m.scheduledAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
        format: formatKey,
        rawFormat: m.format,
        maleCapacity,
        femaleCapacity,
        attendees,
        requiredInterests: [m.category, 'Chill Vibes', 'Local Hangout'],
        perkBadge: m.category === 'Coffee' ? '20% OFF' : 'Reserved Area',
        host,
        matchScore: 92.0
      };
    });

    res.json({ success: true, count: formattedMeets.length, data: formattedMeets });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// POST /api/v1/meets - Create a new Meet
router.post('/', (req, res) => {
  try {
    const {
      title,
      category = 'Coffee',
      format = '1on1',
      venueId = 'venue-hugamug',
      spotName = 'HugaMug Cafe',
      scheduledAt = new Date(Date.now() + 3600 * 1000).toISOString(),
      creatorId = 'usr-1',
      notes = ''
    } = req.body;

    if (!title) {
      return res.status(400).json({ success: false, error: 'Title is required' });
    }

    let maxAttendees = 2;
    let maleCapacity = 1;
    let femaleCapacity = 1;

    if (format === '2m2f' || format === 'twoMaleTwoFemale') {
      maxAttendees = 4;
      maleCapacity = 2;
      femaleCapacity = 2;
    } else if (format === 'equalGroup') {
      maxAttendees = req.body.maxAttendees || 6;
      maleCapacity = Math.floor(maxAttendees / 2);
      femaleCapacity = Math.floor(maxAttendees / 2);
    }

    const meetId = `meet-${Date.now()}`;
    const insertMeet = db.prepare(`
      INSERT INTO meets (id, creator_id, title, category, format, venue_id, spot_name, scheduled_at, status, max_attendees, male_count, female_count, notes)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'open', ?, 1, 0, ?)
    `);

    insertMeet.run(
      meetId,
      creatorId,
      title,
      category,
      format === 'twoMaleTwoFemale' ? '2m2f' : format,
      venueId,
      spotName,
      scheduledAt,
      maxAttendees,
      notes
    );

    // Add creator to attendees
    const insertAtt = db.prepare(`
      INSERT INTO meet_attendees (id, meet_id, user_id, role, arrival_status)
      VALUES (?, ?, ?, 'host', 'pending')
    `);
    insertAtt.run(`att-${meetId}-${creatorId}`, meetId, creatorId);

    res.status(201).json({
      success: true,
      message: 'Meet created successfully',
      data: { id: meetId, title, format, spotName, maxAttendees }
    });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// POST /api/v1/meets/:id/join - Join meet with strict gender quotas
router.post('/:id/join', (req, res) => {
  try {
    const meetId = req.params.id;
    const { userId = 'usr-2' } = req.body;

    const meet = getOne('SELECT * FROM meets WHERE id = ?', meetId);
    if (!meet) return res.status(404).json({ success: false, error: 'Meet not found' });

    const user = getOne('SELECT * FROM users WHERE id = ?', userId);
    if (!user) return res.status(404).json({ success: false, error: 'User not found' });

    // Check if already joined
    const existing = getOne('SELECT id FROM meet_attendees WHERE meet_id = ? AND user_id = ?', meetId, userId);
    if (existing) {
      return res.status(400).json({ success: false, error: 'User is already registered for this meet' });
    }

    // Gender quota validation
    const userGender = user.gender.toLowerCase() === 'man' ? 'male' : 'female';
    let maleCap = 1;
    let femaleCap = 1;
    if (meet.format === '2m2f') {
      maleCap = 2;
      femaleCap = 2;
    } else if (meet.format === 'equalGroup') {
      maleCap = Math.floor(meet.max_attendees / 2);
      femaleCap = Math.floor(meet.max_attendees / 2);
    }

    if (userGender === 'male' && meet.male_count >= maleCap) {
      return res.status(400).json({ success: false, error: `Male quota is full for this ${meet.format} meet.` });
    }
    if (userGender === 'female' && meet.female_count >= femaleCap) {
      return res.status(400).json({ success: false, error: `Female quota is full for this ${meet.format} meet.` });
    }

    // Insert attendee
    db.prepare(`
      INSERT INTO meet_attendees (id, meet_id, user_id, role, arrival_status)
      VALUES (?, ?, ?, 'attendee', 'pending')
    `).run(`att-${meetId}-${userId}`, meetId, userId);

    // Increment count
    if (userGender === 'male') {
      db.prepare('UPDATE meets SET male_count = male_count + 1 WHERE id = ?').run(meetId);
    } else {
      db.prepare('UPDATE meets SET female_count = female_count + 1 WHERE id = ?').run(meetId);
    }

    res.json({ success: true, message: 'Successfully joined meet' });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

module.exports = router;
