const express = require('express');
const router = express.Router();
const { query, getOne, run, db } = require('../db');

function computeAge(dob) {
  if (!dob) return 25;
  const diff = Date.now() - new Date(dob).getTime();
  const ageDate = new Date(diff);
  return Math.abs(ageDate.getUTCFullYear() - 1970) || 25;
}

// GET /api/v1/users - List all users (for Admin Dashboard / Discovery)
router.get('/', (req, res) => {
  try {
    const users = query(`
      SELECT 
        u.id, u.phone, u.email, u.display_name as name, u.dob, u.gender,
        u.interested_in as interestedIn, u.bio, u.occupation, u.education,
        u.display_location as location, u.verification_status as verificationStatus,
        u.created_at as createdAt,
        (SELECT media_url FROM user_media WHERE user_id = u.id AND is_primary = 1 LIMIT 1) as avatarUrl,
        l.height_cm as heightCm, l.zodiac_sign as zodiac, l.drinking, l.smoking, l.workout, l.pets
      FROM users u
      LEFT JOIN user_lifestyle l ON u.id = l.user_id
      ORDER BY u.created_at DESC
    `);

    const formatted = users.map(u => ({
      ...u,
      age: computeAge(u.dob),
      avatarUrl: u.avatarUrl || 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200'
    }));

    res.json({ success: true, count: formatted.length, data: formatted });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// GET /api/v1/users/:id - Get full profile with media and prompts
router.get('/:id', (req, res) => {
  try {
    const user = getOne(`
      SELECT 
        u.id, u.phone, u.email, u.display_name as displayName, u.dob, u.gender,
        u.interested_in as interestedIn, u.bio, u.occupation, u.education,
        u.display_location as displayLocation, u.verification_status as verificationStatus,
        u.created_at as createdAt
      FROM users u
      WHERE u.id = ?
    `, req.params.id);

    if (!user) {
      return res.status(404).json({ success: false, error: 'User not found' });
    }

    const media = query('SELECT id, media_url as url, is_primary as isPrimary, order_index as orderIndex, caption FROM user_media WHERE user_id = ? ORDER BY order_index ASC', user.id);
    const prompts = query('SELECT id, question, answer FROM user_prompts WHERE user_id = ?', user.id);
    const lifestyle = getOne('SELECT * FROM user_lifestyle WHERE user_id = ?', user.id) || {};
    const discovery = getOne('SELECT * FROM user_discovery WHERE user_id = ?', user.id) || {};

    res.json({
      success: true,
      data: {
        ...user,
        age: computeAge(user.dob),
        media,
        prompts,
        lifestyle,
        discovery
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

// PUT /api/v1/users/:id - Update profile details
router.put('/:id', (req, res) => {
  try {
    const { bio, occupation, education, height_cm, drinking, smoking, workout, pets } = req.body;
    const userId = req.params.id;

    if (bio !== undefined || occupation !== undefined || education !== undefined) {
      db.prepare(`
        UPDATE users 
        SET bio = COALESCE(?, bio),
            occupation = COALESCE(?, occupation),
            education = COALESCE(?, education),
            last_active = CURRENT_TIMESTAMP
        WHERE id = ?
      `).run(bio, occupation, education, userId);
    }

    if (height_cm !== undefined || drinking !== undefined || smoking !== undefined || workout !== undefined || pets !== undefined) {
      db.prepare(`
        UPDATE user_lifestyle
        SET height_cm = COALESCE(?, height_cm),
            drinking = COALESCE(?, drinking),
            smoking = COALESCE(?, smoking),
            workout = COALESCE(?, workout),
            pets = COALESCE(?, pets)
        WHERE user_id = ?
      `).run(height_cm, drinking, smoking, workout, pets, userId);
    }

    res.json({ success: true, message: 'Profile updated successfully' });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

module.exports = router;
