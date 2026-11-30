-- Ensure 10 sample vibes, 10 Calicut spots (venues + venue_spots), and sample interests exist for testing.
set search_path = public, extensions;

insert into vibes (name, icon, venue_types, min_size, max_size, window_start, window_end)
select v.name, v.icon, v.venue_types, v.min_size, v.max_size, v.window_start::time, v.window_end::time
from (values
  ('Coffee meetup', 'coffee', '{cafe}'::text[],          1, 3, '07:00', '22:00'),
  ('Morning walk',  'walk',   '{beach,park}'::text[],    1, 5, '05:30', '08:30'),
  ('Football',      'ball',   '{turf}'::text[],          3, 5, '06:00', '22:30'),
  ('Sunday brunch', 'brunch', '{restaurant}'::text[],    1, 4, '09:30', '14:00'),
  ('Night drive',   'car',    '{start_point}'::text[],   1, 3, '19:00', '23:00'),
  ('Weekend party', 'party',  '{partner_venue}'::text[], 3, 5, '18:00', '23:30'),
  ('Board games',   'dice',   '{cafe}'::text[],          2, 4, '10:00', '22:00'),
  ('Beach sunset',  'sunset', '{beach}'::text[],         1, 5, '16:30', '19:00'),
  ('Book club',     'coffee', '{cafe,park}'::text[],     1, 4, '10:00', '20:00'),
  ('Photo walk',    'walk',   '{beach,park}'::text[],    1, 4, '06:00', '18:30')
) as v(name, icon, venue_types, min_size, max_size, window_start, window_end)
where not exists (select 1 from vibes existing where existing.name = v.name);

insert into venues (name, type, area, geo, partner)
select s.name, s.type, s.area, st_setsrid(st_makepoint(s.lng, s.lat), 4326)::geography, s.partner
from (values
  ('Sarovaram Bio Park',          'park',       'Eranhipalam',   75.7885, 11.2742, false),
  ('Kappad Beach',                'beach',      'Kappad',        75.7169, 11.3886, false),
  ('Hilite Mall Food Court',      'cafe',       'Thondayad',     75.8336, 11.2484, true),
  ('Kozhikode Beach South Pier',  'beach',      'South Beach',   75.7676, 11.2478, false)
) as s(name, type, area, lng, lat, partner)
where not exists (select 1 from venues existing where existing.name = s.name);

insert into venue_spots (venue_id, name)
select v.id, sp.spot_name
from (values
  ('Sarovaram Bio Park',         'Main boat jetty entrance'),
  ('Kappad Beach',               'Vasco da Gama monument gate'),
  ('Hilite Mall Food Court',     'Central atrium coffee counter'),
  ('Kozhikode Beach South Pier', 'South pier entrance')
) as sp(venue_name, spot_name)
join venues v on v.name = sp.venue_name
where not exists (
  select 1 from venue_spots existing
  where existing.venue_id = v.id and existing.name = sp.spot_name
);
