-- Starter data for Calicut. Venue names and coordinates are PLACEHOLDERS:
-- replace with real partner venues and check each point on Google Maps before launch.
set search_path = public, extensions;

insert into vibes (name, icon, venue_types, min_size, max_size, window_start, window_end) values
  ('Coffee meetup', 'coffee',   '{cafe}',                  1, 3,  '07:00', '22:00'),
  ('Morning walk',  'walk',     '{beach,park}',            1, 5,  '05:30', '08:30'),
  ('Football',      'ball',     '{turf}',                  3, 5,  '06:00', '22:30'),
  ('Sunday brunch', 'brunch',   '{restaurant}',            1, 4,  '09:30', '14:00'),
  ('Night drive',   'car',      '{start_point}',           1, 3,  '19:00', '23:00'),
  ('Weekend party', 'party',    '{partner_venue}',         3, 5,  '18:00', '23:30'),
  ('Board games',   'dice',     '{cafe}',                  2, 4,  '10:00', '22:00'),
  ('Beach sunset',  'sunset',   '{beach}',                 1, 5,  '16:30', '19:00');

insert into venues (name, type, area, geo, partner) values
  ('Calicut Beach, lighthouse end', 'beach', 'Calicut Beach', st_setsrid(st_makepoint(75.7690, 11.2560), 4326)::geography, false),
  ('Mananchira Square',             'park',  'Mananchira',    st_setsrid(st_makepoint(75.7806, 11.2513), 4326)::geography, false),
  ('[Partner cafe], Beach Road',    'cafe',  'Beach Road',    st_setsrid(st_makepoint(75.7712, 11.2601), 4326)::geography, true),
  ('[Partner turf], Mavoor Road',   'turf',  'Mavoor Road',   st_setsrid(st_makepoint(75.7950, 11.2620), 4326)::geography, true),
  ('[Partner restaurant], SM Street','restaurant','SM Street',st_setsrid(st_makepoint(75.7790, 11.2490), 4326)::geography, true),
  ('[Night drive start point]',     'start_point','Beach Road', st_setsrid(st_makepoint(75.7705, 11.2630), 4326)::geography, false);

insert into venue_spots (venue_id, name) values
  (1, 'Lighthouse gate'), (1, 'Main beach entrance'),
  (2, 'Main gate'),
  (3, 'Table by the front window'),
  (4, 'Turf entrance'),
  (5, 'Reception desk'),
  (6, 'Parking bay near the pier');

insert into venue_offers (venue_id, offer_text) values
  (3, '[OFFER] off your next coffee for two'),
  (5, '[OFFER] off brunch for two');

insert into interests (category, name) values
  ('hobbies','Photography'),('hobbies','Reading'),('hobbies','Cooking'),('hobbies','Painting'),('hobbies','Gaming'),('hobbies','Dancing'),
  ('food','Malabar biryani'),('food','Street food'),('food','Filter coffee'),('food','Sea food'),('food','Desserts'),('food','Arabic food'),
  ('music','Malayalam hits'),('music','Sufi'),('music','Indie'),('music','Hip-hop'),('music','Classical'),('music','Ghazals'),
  ('sports','Football'),('sports','Cricket'),('sports','Gym'),('sports','Running'),('sports','Badminton'),('sports','Yoga'),
  ('movies','Malayalam cinema'),('movies','Thrillers'),('movies','Comedy'),('movies','Anime'),('movies','K-drama'),
  ('travel','Wayanad'),('travel','Beaches'),('travel','Road trips'),('travel','Hill stations'),('travel','Camping');

insert into prompts (text) values
  ('My perfect Sunday in Calicut…'),
  ('I''ll pick the cafe if you…'),
  ('The best biryani in town is…'),
  ('You''ll find me at the beach when…'),
  ('Two truths and a lie…');

insert into preset_messages (code, text, sender_role, reply_codes, is_reply_only, needs_zone, triggers_cancel) values
  ('on_my_way',      'On my way',                     'anyone', '{see_you_soon}', false, false, false),
  ('late_5',         'Running 5 min late',            'anyone', '{no_problem,here_already,late_too}', false, false, false),
  ('late_10',        'Running 10 min late',           'anyone', '{no_problem,here_already,late_too}', false, false, false),
  ('late_15',        'Running 15 min late',           'anyone', '{no_problem,here_already,late_too}', false, false, false),
  ('im_here',        'I''m here',                     'anyone', '{on_my_way,see_you_soon}', false, true, false),
  ('cant_find',      'Can''t find the meeting spot',  'anyone', '{near_entrance,signal_colour,use_tap_talk}', false, true, false),
  ('spot_moved',     'Meeting spot moved',            'host',   '{got_it}', false, false, false),
  ('reminder',       'See you tomorrow',              'host',   '{count_me_in}', false, false, false),
  ('need_cancel',    'Need to cancel',                'anyone', '{}', false, false, true),
  -- reply-only presets
  ('see_you_soon',   'See you soon',                  'anyone', '{}', true, false, false),
  ('no_problem',     'No problem',                    'anyone', '{}', true, false, false),
  ('here_already',   'I''m here already',             'anyone', '{}', true, false, false),
  ('late_too',       'Running late too',              'anyone', '{}', true, false, false),
  ('near_entrance',  'Near the entrance',             'anyone', '{}', true, false, false),
  ('signal_colour',  'Look for the signal colour',    'anyone', '{}', true, false, false),
  ('use_tap_talk',   'Use Tap & Talk',                'anyone', '{}', true, false, false),
  ('got_it',         'Got it',                        'anyone', '{}', true, false, false),
  ('count_me_in',    'Count me in',                   'anyone', '{}', true, false, false);
