const { db, run, getOne } = require('./index');

console.log('[Seed] Starting database seed...');

// Check if venues already seeded
const existingVenues = getOne('SELECT COUNT(*) as count FROM venues');
if (existingVenues && existingVenues.count > 0) {
  console.log(`[Seed] Database already seeded with ${existingVenues.count} venues. Skipping reset.`);
  process.exit(0);
}

// 1. Insert Venues
const venues = [
  {
    id: 'venue-hugamug',
    name: 'HugaMug Cafe',
    category: 'cafe',
    address: 'Beach Road, Vellayil, Kozhikode, Kerala 673032',
    latitude: 11.2588,
    longitude: 75.7804,
    geofence_radius_m: 120.0,
    ble_beacon_uuid: '7fa86b24-4f8e-4a62-9e27-9a84a6c42a01',
    ble_major: 101,
    ble_minor: 1
  },
  {
    id: 'venue-beach',
    name: 'Calicut Beach Walkway',
    category: 'beach',
    address: 'Beach Rd, Silk Street, Kozhikode, Kerala 673001',
    latitude: 11.2612,
    longitude: 75.7725,
    geofence_radius_m: 250.0,
    ble_beacon_uuid: '7fa86b24-4f8e-4a62-9e27-9a84a6c42a02',
    ble_major: 102,
    ble_minor: 1
  },
  {
    id: 'venue-palaxi',
    name: 'Palaxi Cinema, Hilite Mall',
    category: 'cinema',
    address: 'Hilite City, NH 66 Bypass, Kozhikode, Kerala 673014',
    latitude: 11.2482,
    longitude: 75.8340,
    geofence_radius_m: 150.0,
    ble_beacon_uuid: '7fa86b24-4f8e-4a62-9e27-9a84a6c42a03',
    ble_major: 103,
    ble_minor: 1
  },
  {
    id: 'venue-bypass',
    name: 'Late Night Drive, Calicut Bypass',
    category: 'drive',
    address: 'NH 66 Bypass Corridor, Kozhikode, Kerala',
    latitude: 11.2750,
    longitude: 75.8200,
    geofence_radius_m: 300.0,
    ble_beacon_uuid: '7fa86b24-4f8e-4a62-9e27-9a84a6c42a04',
    ble_major: 104,
    ble_minor: 1
  }
];

const insertVenue = db.prepare(`
  INSERT INTO venues (id, name, category, address, latitude, longitude, geofence_radius_m, ble_beacon_uuid, ble_major, ble_minor)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
`);

for (const v of venues) {
  insertVenue.run(v.id, v.name, v.category, v.address, v.latitude, v.longitude, v.geofence_radius_m, v.ble_beacon_uuid, v.ble_major, v.ble_minor);
}
console.log(`[Seed] Seeded ${venues.length} partner venues.`);

// 2. Insert Users
const users = [
  {
    id: 'usr-1',
    phone: '+91 98470 11111',
    email: 'rahul.nair@example.com',
    display_name: 'Rahul Nair',
    dob: '1997-04-12',
    gender: 'Man',
    interested_in: 'Women',
    bio: 'Software engineer by day, acoustic guitarist by night. Looking for genuine coffee conversations.',
    occupation: 'Senior Mobile Dev',
    education: 'NIT Calicut',
    current_lat: 11.2585,
    current_lng: 75.7801,
    display_location: 'Vellayil, Calicut',
    verification_status: 'verified'
  },
  {
    id: 'usr-2',
    phone: '+91 98470 22222',
    email: 'ananya.sharma@example.com',
    display_name: 'Ananya Sharma',
    dob: '1999-08-25',
    gender: 'Woman',
    interested_in: 'Men',
    bio: 'Architect passionate about sustainable spaces and sunset photography on the coastline.',
    occupation: 'Lead Architect',
    education: 'CEPT University',
    current_lat: 11.2590,
    current_lng: 75.7809,
    display_location: 'Beach Rd, Calicut',
    verification_status: 'verified'
  },
  {
    id: 'usr-3',
    phone: '+91 98470 33333',
    email: 'vikram.menon@example.com',
    display_name: 'Vikram Menon',
    dob: '1996-11-03',
    gender: 'Man',
    interested_in: 'Women',
    bio: 'Automobile buff and foodie. Let’s grab Sulaimani and talk about vintage cars.',
    occupation: 'Automotive Specialist',
    education: 'College of Engineering Trivandrum',
    current_lat: 11.2480,
    current_lng: 75.8342,
    display_location: 'Hilite City, Calicut',
    verification_status: 'verified'
  },
  {
    id: 'usr-4',
    phone: '+91 98470 44444',
    email: 'sneha.thomas@example.com',
    display_name: 'Sneha Thomas',
    dob: '1998-02-14',
    gender: 'Woman',
    interested_in: 'Men',
    bio: 'Pediatrician who enjoys indie cinema, sci-fi novels, and weekend badminton matches.',
    occupation: 'Resident Doctor',
    education: 'Calicut Medical College',
    current_lat: 11.2485,
    current_lng: 75.8338,
    display_location: 'Chevayur, Calicut',
    verification_status: 'verified'
  }
];

const insertUser = db.prepare(`
  INSERT INTO users (id, phone, email, display_name, dob, gender, interested_in, bio, occupation, education, current_lat, current_lng, display_location, verification_status)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
`);

for (const u of users) {
  insertUser.run(u.id, u.phone, u.email, u.display_name, u.dob, u.gender, u.interested_in, u.bio, u.occupation, u.education, u.current_lat, u.current_lng, u.display_location, u.verification_status);
}
console.log(`[Seed] Seeded ${users.length} dating profiles.`);

// 3. User Media & Lifestyle
const insertMedia = db.prepare('INSERT INTO user_media (id, user_id, media_url, is_primary, order_index) VALUES (?, ?, ?, ?, ?)');
const insertLifestyle = db.prepare('INSERT INTO user_lifestyle (user_id, height_cm, zodiac_sign, drinking, smoking, workout, pets, languages) VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
const insertPrompt = db.prepare('INSERT INTO user_prompts (id, user_id, question, answer) VALUES (?, ?, ?, ?)');

insertMedia.run('m-1', 'usr-1', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500', 1, 0);
insertLifestyle.run('usr-1', 180, 'Aries', 'Socially', 'Never', 'Active Gym', 'Dog Lover', 'English, Malayalam');
insertPrompt.run('p-1', 'usr-1', 'A quick way to win me over is...', 'Handcrafted pour-over coffee and playing 90s rock on guitar.');

insertMedia.run('m-2', 'usr-2', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500', 1, 0);
insertLifestyle.run('usr-2', 168, 'Virgo', 'Occasionally', 'Never', 'Yoga & Pilates', 'Cat Person', 'English, Hindi, Malayalam');
insertPrompt.run('p-2', 'usr-2', 'I get along best with people who...', 'Notice the hidden design details in everyday buildings.');

insertMedia.run('m-3', 'usr-3', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=500', 1, 0);
insertLifestyle.run('usr-3', 176, 'Scorpio', 'Socially', 'Never', 'Weekend Runner', 'Animal Lover', 'English, Malayalam');
insertPrompt.run('p-3', 'usr-3', 'The hallmark of a great date is...', 'Zero phone-checking and laughing until closing time.');

insertMedia.run('m-4', 'usr-4', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500', 1, 0);
insertLifestyle.run('usr-4', 165, 'Aquarius', 'Non-drinker', 'Never', 'Badminton', 'Pet Friendly', 'English, Malayalam');
insertPrompt.run('p-4', 'usr-4', 'Two truths and a lie...', 'I survived a 48hr hospital shift, I speak 4 languages, I dislike chocolate.');

// 4. Seed Meets
const meets = [
  {
    id: 'meet-1',
    creator_id: 'usr-1',
    title: 'Coffee @ HugaMug',
    category: 'Coffee',
    format: '1on1',
    venue_id: 'venue-hugamug',
    spot_name: 'HugaMug Cafe, Beach Road',
    scheduled_at: new Date(Date.now() + 2 * 3600 * 1000).toISOString(),
    status: 'open',
    max_attendees: 2,
    male_count: 1,
    female_count: 1,
    notes: 'Chill evening coffee date. Let us talk about travel, music, and favorite places in Calicut.'
  },
  {
    id: 'meet-2',
    creator_id: 'usr-2',
    title: 'Morning Walk at Calicut Beach',
    category: 'Walk',
    format: 'equalGroup',
    venue_id: 'venue-beach',
    spot_name: 'Calicut Beach Walkway',
    scheduled_at: new Date(Date.now() + 18 * 3600 * 1000).toISOString(),
    status: 'open',
    max_attendees: 4,
    male_count: 2,
    female_count: 1,
    notes: 'Fresh sea breeze walk followed by tender coconut water. Equal male/female group.'
  },
  {
    id: 'meet-3',
    creator_id: 'usr-3',
    title: 'Drive at Late Night',
    category: 'Drive',
    format: '2m2f',
    venue_id: 'venue-bypass',
    spot_name: 'Calicut Bypass Corridor',
    scheduled_at: new Date(Date.now() + 8 * 3600 * 1000).toISOString(),
    status: 'locked',
    max_attendees: 4,
    male_count: 2,
    female_count: 2,
    notes: '2 Boys & 2 Girls scenic highway cruise with midnight tea at Highway Treat.'
  },
  {
    id: 'meet-4',
    creator_id: 'usr-4',
    title: 'Movie at Palaxi',
    category: 'Movie',
    format: 'equalGroup',
    venue_id: 'venue-palaxi',
    spot_name: 'Palaxi Cinema, Hilite Mall',
    scheduled_at: new Date(Date.now() + 28 * 3600 * 1000).toISOString(),
    status: 'open',
    max_attendees: 6,
    male_count: 2,
    female_count: 2,
    notes: 'Friday night IMAX screening with equal group proportions and post-show bites.'
  }
];

const insertMeet = db.prepare(`
  INSERT INTO meets (id, creator_id, title, category, format, venue_id, spot_name, scheduled_at, status, max_attendees, male_count, female_count, notes)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
`);

const insertAttendee = db.prepare(`
  INSERT INTO meet_attendees (id, meet_id, user_id, role, arrival_status)
  VALUES (?, ?, ?, ?, ?)
`);

for (const m of meets) {
  insertMeet.run(m.id, m.creator_id, m.title, m.category, m.format, m.venue_id, m.spot_name, m.scheduled_at, m.status, m.max_attendees, m.male_count, m.female_count, m.notes);
  insertAttendee.run(`att-${m.id}-creator`, m.id, m.creator_id, 'host', 'pending');
}

// Add Rahul & Ananya to meet-1
insertAttendee.run('att-meet1-ananya', 'meet-1', 'usr-2', 'attendee', 'pending');

console.log(`[Seed] Seeded ${meets.length} meets with attendee records.`);
console.log('[Seed] Database initialization complete!');
