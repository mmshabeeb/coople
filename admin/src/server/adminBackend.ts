import { getAdminClient } from '@/lib/supabaseAdmin';
import type { AdminSnapshot } from './types';

function createInitialSnapshot(): AdminSnapshot {
  return {
    connectedToSupabase: Boolean(getAdminClient()),
    autoPassedToday: 8,
    dashboardByPeriod: {
      today: {
        kicker: 'CALICUT · TODAY',
        urgentReports: 1,
        oldestUrgentNote: 'Oldest 22 min · target under 1 hour',
        verificationQueue: 12,
        manualLookNote: '4 need a manual look',
        atCutoff3h: 2,
        atCutoffNote: '1 short of women, 1 short of men',
        accountsPaused: 2,
        accountsPausedNote: '3 strikes in 60 days',
        meetupsPublished: 9,
        meetupsDelta: '+12%',
        meetupsSplit: '6 × 1+1 · 3 groups',
        fillRatePct: 67,
        fillRateDelta: '+4%',
        noShowRatePct: 3.2,
        noShowDelta: '-0.8%',
        mutualMatches: 5,
        mutualDelta: '+2',
        matchesPerMeetup: '0.55 per meetup',
        couponsUsed: 2,
        couponsIssuedNote: 'of 4 issued',
        signups: [
          { day: '9a', men: 4, women: 2 },
          { day: '11a', men: 7, women: 3 },
          { day: '1p', men: 5, women: 3 },
          { day: '3p', men: 8, women: 4 },
          { day: '5p', men: 9, women: 5 },
          { day: '7p', men: 6, women: 3 },
          { day: '9p', men: 3, women: 2 },
        ],
        totalMenSignups: 42,
        totalWomenSignups: 22,
        menPerWomanRatio: '1.9 men per woman',
        funnel: [
          { label: 'Published', count: 9, pct: 100 },
          { label: 'Got at least 1 joiner', count: 8, pct: 89 },
          { label: 'Ratio full by cut-off', count: 6, pct: 67 },
          { label: 'Everyone met (checked in)', count: 5, pct: 56 },
          { label: 'At least 1 mutual match', count: 3, pct: 33 },
        ],
        funnelNote:
          'Biggest drop: published → full ratio. Most unfilled seats are women’s seats.',
      },
      week: {
        kicker: 'CALICUT · THIS WEEK',
        urgentReports: 1,
        oldestUrgentNote: 'Oldest 22 min · target under 1 hour',
        verificationQueue: 12,
        manualLookNote: '4 need a manual look',
        atCutoff3h: 3,
        atCutoffNote: '2 short of women, 1 short of men',
        accountsPaused: 2,
        accountsPausedNote: '3 strikes in 60 days',
        meetupsPublished: 42,
        meetupsDelta: '+18%',
        meetupsSplit: '27 × 1+1 · 15 groups',
        fillRatePct: 61,
        fillRateDelta: '+6%',
        noShowRatePct: 4.8,
        noShowDelta: '-1.2%',
        mutualMatches: 19,
        mutualDelta: '+5',
        matchesPerMeetup: '0.45 per meetup',
        couponsUsed: 7,
        couponsIssuedNote: 'of 13 issued',
        signups: [
          { day: 'Mon', men: 18, women: 7 },
          { day: 'Tue', men: 20, women: 8 },
          { day: 'Wed', men: 22, women: 8 },
          { day: 'Thu', men: 24, women: 9 },
          { day: 'Fri', men: 28, women: 11 },
          { day: 'Sat', men: 17, women: 8 },
          { day: 'Sun', men: 19, women: 10 },
        ],
        totalMenSignups: 148,
        totalWomenSignups: 61,
        menPerWomanRatio: '2.4 men per woman',
        funnel: [
          { label: 'Published', count: 42, pct: 100 },
          { label: 'Got at least 1 joiner', count: 36, pct: 86 },
          { label: 'Ratio full by cut-off', count: 26, pct: 62 },
          { label: 'Everyone met (checked in)', count: 23, pct: 55 },
          { label: 'At least 1 mutual match', count: 14, pct: 33 },
        ],
        funnelNote:
          'Biggest drop: published → full ratio. Most unfilled seats are women’s seats.',
      },
      '30d': {
        kicker: 'CALICUT · LAST 30 DAYS',
        urgentReports: 1,
        oldestUrgentNote: 'Oldest 22 min · target under 1 hour',
        verificationQueue: 12,
        manualLookNote: '4 need a manual look',
        atCutoff3h: 3,
        atCutoffNote: '2 short of women, 1 short of men',
        accountsPaused: 5,
        accountsPausedNote: '3 strikes in 60 days',
        meetupsPublished: 164,
        meetupsDelta: '+24%',
        meetupsSplit: '104 × 1+1 · 60 groups',
        fillRatePct: 64,
        fillRateDelta: '+9%',
        noShowRatePct: 5.1,
        noShowDelta: '-1.9%',
        mutualMatches: 74,
        mutualDelta: '+19',
        matchesPerMeetup: '0.45 per meetup',
        couponsUsed: 29,
        couponsIssuedNote: 'of 52 issued',
        signups: [
          { day: 'W1', men: 112, women: 48 },
          { day: 'W2', men: 128, women: 55 },
          { day: 'W3', men: 140, women: 61 },
          { day: 'W4', men: 148, women: 61 },
        ],
        totalMenSignups: 528,
        totalWomenSignups: 225,
        menPerWomanRatio: '2.3 men per woman',
        funnel: [
          { label: 'Published', count: 164, pct: 100 },
          { label: 'Got at least 1 joiner', count: 143, pct: 87 },
          { label: 'Ratio full by cut-off', count: 105, pct: 64 },
          { label: 'Everyone met (checked in)', count: 93, pct: 57 },
          { label: 'At least 1 mutual match', count: 59, pct: 36 },
        ],
        funnelNote:
          'Biggest drop: published → full ratio. Most unfilled seats are women’s seats.',
      },
    },
    spotsThisWeek: [
      {
        venueId: 1,
        spot: 'Calicut Beach, lighthouse end',
        meetups: 14,
        filledPct: 71,
        noShows: 1,
        matches: 6,
        partnerText: 'No',
      },
      {
        venueId: 3,
        spot: '[Partner cafe], Beach Road',
        meetups: 11,
        filledPct: 64,
        noShows: 0,
        matches: 5,
        partnerText: 'Yes · 3 coupons used',
      },
      {
        venueId: 4,
        spot: '[Partner turf], Mavoor Road',
        meetups: 4,
        filledPct: 50,
        noShows: 2,
        matches: 1,
        partnerText: 'Yes',
      },
      {
        venueId: 2,
        spot: 'Mananchira Square',
        meetups: 3,
        filledPct: 33,
        noShows: 0,
        matches: 0,
        partnerText: 'No',
      },
    ],
    reports: [
      {
        id: 'rep-1',
        urgent: true,
        ago: '22 min',
        status: 'Open',
        title: 'Made me uncomfortable after the meetup',
        meetupLine: 'Coffee 1+1 · [Partner cafe] · today 5:00 PM',
        reportedAtText: 'reported 22 min ago',
        reportedPerson: {
          userId: 'u-rahul',
          name: 'Rahul K.',
          age: 29,
          meta: '6 meetups · 0 no-shows · 1 earlier report (dismissed)',
        },
        reportedBy: {
          name: 'Neha S.',
          age: 25,
        },
        whatTheyWrote:
          'He kept asking for my number after we left the cafe and followed me to the parking area.',
        timeline: [
          '5:02 PM both arrived (150 m zone)',
          "5:06 PM both tapped We've met (Bluetooth)",
          '5:11 PM talk timer ended',
          '5:58 PM Neha left the zone · 6:03 PM report sent',
        ],
      },
      {
        id: 'rep-2',
        urgent: false,
        ago: '3 h',
        status: 'Open',
        title: 'Asked for Instagram in Tap & Talk',
        meetupLine: 'Sunrise walk 3+3 · Calicut Beach · today 6:00 AM',
        reportedAtText: 'reported 3 h ago',
        reportedPerson: {
          userId: 'u-fahad',
          name: 'Fahad M.',
          age: 28,
          meta: '1 meetup · 1 no-show · 3 strikes',
        },
        reportedBy: {
          name: 'Divya R.',
          age: 27,
        },
        whatTheyWrote:
          'Asked for social handles repeatedly while trying to locate each other.',
        timeline: [
          '5:58 AM both arrived (150 m zone)',
          '6:04 AM group checked in',
          '6:22 AM talk timer ended · 6:40 AM report sent',
        ],
      },
      {
        id: 'rep-3',
        urgent: false,
        ago: '1 day',
        status: 'Open',
        title: 'Photo does not look like him',
        meetupLine: 'Football 5+5 · [Partner turf]',
        reportedAtText: 'reported 1 day ago',
        reportedPerson: {
          userId: 'u-ameen',
          name: 'Ameen P.',
          age: 26,
          meta: '3 meetups · 0 no-shows · clean record',
        },
        reportedBy: {
          name: 'Sana T.',
          age: 25,
        },
        whatTheyWrote:
          'Verified photo looked much older than the person who arrived at the turf.',
        timeline: [
          '7:55 PM arrived at turf entrance',
          '8:10 PM checked in · 9:15 PM report sent',
        ],
      },
    ],
    verifications: [
      {
        id: 'kyc-1',
        userId: 'u-sana',
        name: 'Sana T.',
        age: 25,
        flag: 'Low match',
        flagTone: 'amber',
        photoScores: [92, 41, 88],
        idCheck: 'Passed · DigiLocker',
        genderOnId: 'Woman (matches profile)',
        ageFromId: '25 (matches)',
        status: 'pending',
      },
      {
        id: 'kyc-2',
        userId: 'u-arjun',
        name: 'Arjun V.',
        age: 31,
        flag: 'Gender mismatch',
        flagTone: 'pink',
        photoScores: [90, 93, 89],
        idCheck: 'Passed · vendor',
        genderOnId: 'Man · profile says woman',
        ageFromId: '31 (matches)',
        status: 'pending',
      },
      {
        id: 'kyc-3',
        userId: 'u-riya',
        name: 'Riya M.',
        age: 28,
        flag: 'Retry',
        flagTone: 'amber',
        photoScores: [78, 80, 75],
        idCheck: 'Passed · DigiLocker',
        genderOnId: 'Woman (matches profile)',
        ageFromId: '28 (matches)',
        status: 'pending',
      },
      {
        id: 'kyc-4',
        userId: 'u-faiz',
        name: 'Faiz A.',
        age: 19,
        flag: 'Age check',
        flagTone: 'amber',
        photoScores: [94, 91, 95],
        idCheck: 'Passed · vendor',
        genderOnId: 'Man (matches profile)',
        ageFromId: '19 (profile says 22)',
        status: 'pending',
      },
    ],
    meetups: [
      {
        id: 'm-1',
        when: 'Today 5:00 PM',
        meetupLabel: 'Coffee',
        sizeTag: '1+1',
        spot: '[Partner cafe], Beach Road',
        men: '1/1',
        women: '1/1',
        status: 'Full',
        host: 'Neha S.',
        bucket: 'upcoming',
      },
      {
        id: 'm-2',
        when: 'Today 7:00 PM',
        meetupLabel: 'Coffee',
        sizeTag: '1+1',
        spot: '[Cafe], Mananchira',
        men: '1/1',
        women: '0/1',
        status: 'Open',
        host: 'Arjun V.',
        bucket: 'upcoming',
      },
      {
        id: 'm-3',
        when: 'Sat 4:00 PM',
        meetupLabel: 'Board games',
        sizeTag: '2+2',
        spot: '[Partner cafe], Beach Road',
        men: '2/2',
        women: '1/2',
        status: 'Cut-off in 3 h',
        host: 'Divya R.',
        bucket: 'at_risk',
      },
      {
        id: 'm-4',
        when: 'Sun 6:00 AM',
        meetupLabel: 'Morning walk',
        sizeTag: '3+3',
        spot: 'Calicut Beach',
        men: '2/3',
        women: '3/3',
        status: 'Open',
        host: 'Neha S.',
        bucket: 'upcoming',
      },
    ],
    users: [
      {
        id: 'u-neha',
        initial: 'N',
        name: 'Neha S.',
        gender: 'Woman',
        age: 25,
        joined: '12 Oct',
        verified: 'Yes',
        meetups: 7,
        noShows: 0,
        strikes: 0,
        status: 'Active',
        history: [
          'Hosted 4 meetups, host score 4.8',
          '2 mutual matches',
          'Reported 1 person (today)',
        ],
      },
      {
        id: 'u-rahul',
        initial: 'R',
        name: 'Rahul K.',
        gender: 'Man',
        age: 29,
        joined: '03 Oct',
        verified: 'Yes',
        meetups: 6,
        noShows: 0,
        strikes: 0,
        status: 'Under review',
        history: [
          'Attended 6 meetups, 0 no-shows',
          '1 earlier report (dismissed)',
          '1 urgent open report (today)',
        ],
      },
      {
        id: 'u-fahad',
        initial: 'F',
        name: 'Fahad M.',
        gender: 'Man',
        age: 28,
        joined: '22 Sep',
        verified: 'Yes',
        meetups: 1,
        noShows: 1,
        strikes: 3,
        status: 'Paused',
        history: [
          '1 late cancellation + 1 no-show',
          '3 strikes in 60 days (auto-paused 30 days)',
        ],
      },
      {
        id: 'u-divya',
        initial: 'D',
        name: 'Divya R.',
        gender: 'Woman',
        age: 27,
        joined: '18 Oct',
        verified: 'Yes',
        meetups: 2,
        noShows: 1,
        strikes: 2,
        status: 'Active',
        history: ['Hosted 1 group board-games meetup', '2 active strikes'],
      },
      {
        id: 'u-sana',
        initial: 'S',
        name: 'Sana T.',
        gender: 'Woman',
        age: 25,
        joined: 'Today',
        verified: 'Pending',
        meetups: 0,
        noShows: 0,
        strikes: 0,
        status: 'Not verified',
        history: ['In verification queue (Low match 41%)'],
      },
      {
        id: 'u-ameen',
        initial: 'A',
        name: 'Ameen P.',
        gender: 'Man',
        age: 26,
        joined: '05 Nov',
        verified: 'Yes',
        meetups: 3,
        noShows: 0,
        strikes: 0,
        status: 'Active',
        history: ['Attended 3 meetups, 0 no-shows', '1 open photo check'],
      },
    ],
    venues: [
      {
        id: 1,
        name: 'Calicut Beach, lighthouse end',
        type: 'Beach',
        area: 'Calicut Beach',
        isPartner: false,
        pinCount: 14,
        pinX: 29,
        pinY: 28,
        spots: [
          { id: 1, name: 'Lighthouse gate' },
          { id: 2, name: 'Main beach entrance' },
        ],
        offerText: null,
        allowedVibes: ['Morning walk', 'Beach sunset'],
        meetupsPerWeek: 14,
        followers: 212,
        safetyReports: 0,
        active: true,
      },
      {
        id: 3,
        name: '[Partner cafe], Beach Road',
        type: 'Cafe',
        area: 'Beach Road',
        isPartner: true,
        pinCount: 11,
        pinX: 33,
        pinY: 67,
        spots: [
          { id: 4, name: 'Table by the front window' },
          { id: 5, name: 'Garden courtyard table' },
        ],
        offerText: '[OFFER] off your next coffee for two',
        allowedVibes: ['Coffee meetup', 'Board games'],
        meetupsPerWeek: 11,
        followers: 184,
        safetyReports: 1,
        active: true,
      },
      {
        id: 4,
        name: '[Partner turf], Mavoor Road',
        type: 'Turf',
        area: 'Mavoor Road',
        isPartner: true,
        pinCount: 4,
        pinX: 78,
        pinY: 23,
        spots: [{ id: 6, name: 'Turf entrance gate' }],
        offerText: '[OFFER] off turf slot on rematch',
        allowedVibes: ['Football'],
        meetupsPerWeek: 4,
        followers: 96,
        safetyReports: 1,
        active: true,
      },
      {
        id: 2,
        name: 'Mananchira Square',
        type: 'Park',
        area: 'Mananchira',
        isPartner: false,
        pinCount: 3,
        pinX: 61,
        pinY: 54,
        spots: [{ id: 3, name: 'Musical fountain gate' }],
        offerText: null,
        allowedVibes: ['Morning walk', 'Coffee meetup'],
        meetupsPerWeek: 3,
        followers: 74,
        safetyReports: 0,
        active: true,
      },
      {
        id: 5,
        name: 'Sarovaram Bio Park',
        type: 'Park',
        area: 'Eranhipalam',
        isPartner: false,
        pinCount: 2,
        pinX: 78,
        pinY: 83,
        spots: [{ id: 7, name: 'Main boat jetty entrance' }],
        offerText: null,
        allowedVibes: ['Morning walk'],
        meetupsPerWeek: 2,
        followers: 58,
        safetyReports: 0,
        active: true,
      },
    ],
    vibes: [
      {
        id: 1,
        color: '#F7B58F',
        name: 'Coffee meetup',
        venueTypes: 'Cafe',
        sizes: '1+1 to 3+3',
        timeWindow: '7:00 AM – 10:00 PM',
        meetupsPerWeek: 27,
        active: true,
      },
      {
        id: 2,
        color: '#7EE0B0',
        name: 'Morning walk',
        venueTypes: 'Beach, park',
        sizes: '1+1 to 5+5',
        timeWindow: '5:30 – 8:30 AM',
        meetupsPerWeek: 9,
        active: true,
      },
      {
        id: 3,
        color: '#B79CFF',
        name: 'Football',
        venueTypes: 'Turf',
        sizes: '3+3 to 5+5',
        timeWindow: '6:00 AM – 10:30 PM',
        meetupsPerWeek: 4,
        active: true,
      },
      {
        id: 4,
        color: '#F0508A',
        name: 'Sunday brunch',
        venueTypes: 'Restaurant',
        sizes: '1+1 to 4+4',
        timeWindow: '9:30 AM – 2:00 PM',
        meetupsPerWeek: 3,
        active: true,
      },
      {
        id: 5,
        color: '#FF9F6B',
        name: 'Beach sunset',
        venueTypes: 'Beach',
        sizes: '1+1 to 5+5',
        timeWindow: '4:30 – 7:00 PM',
        meetupsPerWeek: 2,
        active: true,
      },
      {
        id: 6,
        color: '#8FD3FF',
        name: 'Board games',
        venueTypes: 'Cafe',
        sizes: '2+2 to 4+4',
        timeWindow: '10:00 AM – 10:00 PM',
        meetupsPerWeek: 2,
        active: true,
      },
      {
        id: 7,
        color: '#C6B5FF',
        name: 'Night drive',
        venueTypes: 'Start point',
        sizes: '1+1 to 3+3',
        timeWindow: '7:00 – 11:00 PM',
        meetupsPerWeek: 0,
        active: false,
      },
      {
        id: 8,
        color: '#FFD166',
        name: 'Weekend party',
        venueTypes: 'Partner venue',
        sizes: '3+3 to 5+5',
        timeWindow: '6:00 – 11:30 PM',
        meetupsPerWeek: 1,
        active: true,
      },
      {
        id: 9,
        color: '#F7B58F',
        name: 'Book club',
        venueTypes: 'Cafe, park',
        sizes: '1+1 to 4+4',
        timeWindow: '10:00 AM – 8:00 PM',
        meetupsPerWeek: 1,
        active: true,
      },
      {
        id: 10,
        color: '#7EE0B0',
        name: 'Photo walk',
        venueTypes: 'Beach, park',
        sizes: '1+1 to 4+4',
        timeWindow: '6:00 AM – 6:30 PM',
        meetupsPerWeek: 2,
        active: true,
      },
    ],
    interests: [
      { id: 1, category: 'hobbies', name: 'Photography', active: true },
      { id: 2, category: 'hobbies', name: 'Reading', active: true },
      { id: 3, category: 'food', name: 'Malabar biryani', active: true },
      { id: 4, category: 'food', name: 'Filter coffee', active: true },
      { id: 5, category: 'music', name: 'Malayalam hits', active: true },
      { id: 6, category: 'music', name: 'Indie', active: true },
      { id: 7, category: 'sports', name: 'Football', active: true },
      { id: 8, category: 'sports', name: 'Badminton', active: true },
      { id: 9, category: 'movies', name: 'Malayalam cinema', active: true },
      { id: 10, category: 'travel', name: 'Wayanad', active: true },
    ],
    presets: [
      {
        code: 'on_my_way',
        text: 'On my way',
        senderRole: 'anyone',
        needsZone: false,
      },
      {
        code: 'late_10',
        text: 'Running 10 min late',
        senderRole: 'anyone',
        needsZone: false,
      },
      {
        code: 'wearing_blue',
        text: "I'm wearing blue · at the spot",
        senderRole: 'anyone',
        needsZone: true,
      },
      {
        code: 'where_are_you',
        text: 'Which entrance are you near?',
        senderRole: 'anyone',
        needsZone: true,
      },
      {
        code: 'see_you_soon',
        text: 'See you soon',
        senderRole: 'reply_only',
        needsZone: false,
      },
    ],
    settings: [
      {
        key: 'deposit_inr',
        valueInt: 99,
        description: 'Refundable show-up deposit in INR',
      },
      {
        key: 'group_size_cap',
        valueInt: 5,
        description: 'Launch cap per gender (5+5)',
      },
      {
        key: 'invite_max_open_per_meetup',
        valueInt: 3,
        description: 'Max open invites per meetup',
      },
      {
        key: 'invite_max_per_day',
        valueInt: 10,
        description: 'Max invites a host can send per day',
      },
      {
        key: 'talk_minutes_one_on_one',
        valueInt: 5,
        description: 'Tap & Talk timer length for 1+1 (minutes)',
      },
      {
        key: 'talk_minutes_group',
        valueInt: 15,
        description: 'Check-in timer length for groups (minutes)',
      },
      {
        key: 'spot_alert_max_per_day',
        valueInt: 3,
        description: 'Max spot alerts sent per user per day',
      },
    ],
  };
}

const g = globalThis as unknown as { __coopleAdminStore?: AdminSnapshot };

export function getStore(): AdminSnapshot {
  if (!g.__coopleAdminStore) {
    g.__coopleAdminStore = createInitialSnapshot();
  }
  return g.__coopleAdminStore;
}

const VIBE_COLORS: Record<string, string> = {
  coffee: '#F7B58F',
  walk: '#7EE0B0',
  ball: '#B79CFF',
  brunch: '#F0508A',
  sunset: '#FF9F6B',
  dice: '#8FD3FF',
  car: '#C6B5FF',
  party: '#FFD166',
};

export async function getLiveStore(): Promise<AdminSnapshot> {
  const store = getStore();
  const admin = getAdminClient();
  if (!admin) return store;

  try {
    const [vibesRes, interestsRes, venuesRes, spotsRes, kycRes, usersRes] = await Promise.all([
      admin.from('vibes').select('*').order('id'),
      admin.from('interests').select('*').order('id'),
      admin.from('venues').select('id,name,type,area,partner,active').order('id'),
      admin.from('venue_spots').select('id,venue_id,name').order('id'),
      admin
        .from('kyc_verifications')
        .select('id,user_id,vendor,vendor_ref,reason,status,created_at')
        .eq('status', 'pending')
        .order('created_at', { ascending: false })
        .limit(20),
      admin
        .from('profiles')
        .select('id,first_name,gender,dob,verified_at,host_score,banned_until')
        .order('created_at', { ascending: false })
        .limit(50),
    ]);

    if (vibesRes.data && vibesRes.data.length > 0) {
      store.vibes = vibesRes.data.map((v) => ({
        id: v.id as number,
        color: VIBE_COLORS[(v.icon as string) ?? 'coffee'] ?? '#F7B58F',
        name: v.name as string,
        venueTypes: Array.isArray(v.venue_types)
          ? (v.venue_types as string[]).join(', ')
          : String(v.venue_types ?? ''),
        sizes: `${v.min_size ?? 1}+${v.min_size ?? 1} to ${v.max_size ?? 5}+${v.max_size ?? 5}`,
        timeWindow: `${String(v.window_start ?? '07:00').slice(0, 5)} – ${String(v.window_end ?? '22:00').slice(0, 5)}`,
        meetupsPerWeek:
          store.vibes.find((existing) => existing.id === v.id)
            ?.meetupsPerWeek ?? 0,
        active: Boolean(v.active ?? true),
      }));
    }

    if (interestsRes.data && interestsRes.data.length > 0) {
      store.interests = interestsRes.data.map((i) => ({
        id: i.id as number,
        category: String(i.category ?? 'general'),
        name: String(i.name ?? ''),
        active: Boolean(i.active ?? true),
      }));
    }

    if (venuesRes.data && venuesRes.data.length > 0) {
      const spotsByVenue = new Map<number, { id: number; name: string }[]>();
      for (const sp of spotsRes.data ?? []) {
        const vid = sp.venue_id as number;
        const list = spotsByVenue.get(vid) ?? [];
        list.push({ id: sp.id as number, name: String(sp.name ?? '') });
        spotsByVenue.set(vid, list);
      }
      store.venues = venuesRes.data.map((ve, idx) => {
        const prev = store.venues.find((x) => x.id === ve.id);
        return {
          id: ve.id as number,
          name: String(ve.name ?? ''),
          type: String(ve.type ?? 'spot'),
          area: String(ve.area ?? 'Calicut'),
          isPartner: Boolean(ve.partner ?? false),
          pinCount: prev?.pinCount ?? 0,
          pinX: prev?.pinX ?? (22 + ((idx * 17) % 62)),
          pinY: prev?.pinY ?? (24 + ((idx * 23) % 58)),
          spots: spotsByVenue.get(ve.id as number) ?? prev?.spots ?? [],
          offerText: prev?.offerText ?? null,
          allowedVibes: prev?.allowedVibes ?? [],
          meetupsPerWeek: prev?.meetupsPerWeek ?? 0,
          followers: prev?.followers ?? 0,
          safetyReports: prev?.safetyReports ?? 0,
          active: Boolean(ve.active ?? true),
        };
      });
    }
    if (kycRes.data && kycRes.data.length > 0) {
      const userIds = Array.from(
        new Set(kycRes.data.map((k) => String(k.user_id)))
      );
      const { data: profs } = await admin
        .from('profiles')
        .select('id,first_name,gender,dob')
        .in('id', userIds);
      const profById = new Map(
        (profs ?? []).map((p) => [String(p.id), p])
      );

      const liveItems = await Promise.all(
        kycRes.data.map(async (k) => {
          const prof = profById.get(String(k.user_id));
          const dobStr = prof?.dob ? String(prof.dob) : null;
          let age = 24;
          if (dobStr) {
            const dob = new Date(dobStr);
            const now = new Date();
            age = now.getFullYear() - dob.getFullYear();
          }
          const rawRef = k.vendor_ref ? String(k.vendor_ref) : '';
          let paths: string[] = [];
          if (rawRef.startsWith('[')) {
            try {
              const parsed = JSON.parse(rawRef);
              if (Array.isArray(parsed)) {
                paths = parsed.map(String);
              }
            } catch {
              // ignore malformed JSON
            }
          } else if (rawRef.includes('/')) {
            paths = [rawRef];
          }
          const challengeLabels = k.reason
            ? String(k.reason)
                .split(',')
                .map((s) => s.trim())
            : [];
          const selfieImages: { label: string; url: string }[] = [];
          for (let i = 0; i < paths.length; i++) {
            const p = paths[i];
            if (!p.includes('/')) continue;
            const signed = await admin.storage
              .from('coople_storage')
              .createSignedUrl(p, 3600);
            if (signed.data?.signedUrl) {
              selfieImages.push({
                label: challengeLabels[i] ?? (i === 0 ? 'straight' : `step ${i}`),
                url: signed.data.signedUrl,
              });
            }
          }
          const videoUrl = selfieImages[0]?.url ?? null;
          return {
            id: String(k.id),
            userId: String(k.user_id),
            name: String(prof?.first_name ?? 'User'),
            age,
            flag:
              k.vendor === 'in_app_selfie'
                ? 'Live selfie (4 photos)'
                : 'Manual review',
            flagTone: 'pink' as const,
            photoScores: [95, 92, 90],
            idCheck: 'Selfie images',
            genderOnId: String(prof?.gender ?? '—'),
            ageFromId: String(age),
            videoUrl,
            selfieImages,
            challenges: k.reason ? String(k.reason) : null,
            status: 'pending' as const,
          };
        })
      );

      const liveIds = new Set(liveItems.map((x) => x.id));
      const seededFallback = store.verifications.filter(
        (v) => !liveIds.has(v.id) && v.status === 'pending'
      );
      store.verifications = [...liveItems, ...seededFallback];
    }

    if (usersRes.data && usersRes.data.length > 0) {
      const liveUsers = usersRes.data.map((p) => {
        const dobStr = p.dob ? String(p.dob) : null;
        let age = 24;
        if (dobStr) {
          const dob = new Date(dobStr);
          age = new Date().getFullYear() - dob.getFullYear();
        }
        const isPaused =
          p.banned_until != null && new Date(String(p.banned_until)) > new Date();
        const firstName = String(p.first_name ?? 'User');
        return {
          id: String(p.id),
          initial: firstName.slice(0, 1).toUpperCase(),
          name: firstName,
          gender: String(p.gender ?? '—'),
          age,
          verified: p.verified_at != null ? ('Yes' as const) : ('Pending' as const),
          meetups: 0,
          noShows: 0,
          strikes: 0,
          status: isPaused ? ('Paused' as const) : ('Active' as const),
          joined: 'Live',
          hostScore:
            p.host_score != null ? Number(p.host_score).toFixed(1) : '—',
          reportsCount: 0,
          history: [
            p.verified_at != null
              ? 'Selfie verified'
              : 'Selfie verification pending',
          ],
        };
      });
      const liveUserIds = new Set(liveUsers.map((u) => u.id));
      store.users = [
        ...liveUsers,
        ...store.users.filter((u) => !liveUserIds.has(u.id)),
      ];
    }
  } catch {
    // Keep existing store snapshot if Supabase is unreachable
  }

  return store;
}

export async function handleReportAction(
  id: string,
  action: 'pause' | 'warn' | 'no_action' | 'call'
) {
  const store = getStore();
  const rep = store.reports.find((r) => r.id === id);
  if (!rep) return null;

  if (action !== 'call') {
    rep.status = 'Closed';
    rep.actionTaken = action;
  }

  const targetUser = store.users.find(
    (u) => u.id === rep.reportedPerson.userId
  );
  if (action === 'pause' && targetUser) {
    targetUser.status = 'Paused';
    for (const p of ['today', 'week', '30d'] as const) {
      store.dashboardByPeriod[p].accountsPaused += 1;
    }
  } else if (action === 'warn' && targetUser) {
    targetUser.strikes += 1;
    targetUser.history.unshift('Warned + 1 strike added by admin');
  }

  const admin = getAdminClient();
  if (admin && action !== 'call') {
    const dbAction = action === 'no_action' ? 'dismissed' : 'reviewed';
    const pauseDays = action === 'pause' ? 30 : 0;
    await admin.rpc('admin_resolve_report', {
      p_report_id: id,
      p_action: dbAction,
      p_pause_days: pauseDays,
    });
  }

  return store;
}

export async function handleVerificationAction(
  id: string,
  action: 'approve' | 'ask_new_selfie' | 'reject'
) {
  const store = getStore();
  const item = store.verifications.find((v) => v.id === id);
  if (!item) return null;

  item.status =
    action === 'approve'
      ? 'approved'
      : action === 'ask_new_selfie'
        ? 'retry'
        : 'rejected';

  const user = store.users.find((u) => u.id === item.userId);
  if (user && action === 'approve') {
    user.verified = 'Yes';
    user.status = 'Active';
  }

  const admin = getAdminClient();
  if (admin) {
    if (action === 'approve') {
      await admin.rpc('service_set_kyc_verified', {
        p_user_id: item.userId,
        p_provider: 'admin_manual',
        p_provider_ref: `manual-${Date.now()}`,
        p_confidence: 1.0,
      });
      await admin
        .from('kyc_verifications')
        .update({ status: 'verified', verified_at: new Date().toISOString() })
        .eq('id', item.id);
    } else {
      await admin
        .from('kyc_verifications')
        .update({
          status: 'rejected',
          reason: action === 'ask_new_selfie' ? 'Ask new selfie' : 'Rejected',
        })
        .eq('id', item.id);
    }
  }

  return store;
}

export async function handleForceCancelMeetup(id: string) {
  const store = getStore();
  const meetup = store.meetups.find((m) => m.id === id);
  if (!meetup) return null;
  meetup.status = 'Cancelled';
  meetup.bucket = 'past';

  const admin = getAdminClient();
  if (admin) {
    await admin.rpc('admin_force_cancel_meetup', { p_meetup: id });
  }
  return store;
}

export async function handleUserAction(
  id: string,
  action: 'remove_strike' | 'reset_verification' | 'pause_30d'
) {
  const store = getStore();
  const user = store.users.find((u) => u.id === id);
  if (!user) return null;

  if (action === 'remove_strike' && user.strikes > 0) {
    user.strikes -= 1;
    user.history.unshift('1 strike removed by admin');
    if (user.strikes < 3 && user.status === 'Paused') {
      user.status = 'Active';
    }
  } else if (action === 'reset_verification') {
    user.verified = 'Pending';
    user.status = 'Not verified';
    user.history.unshift('Verification reset — asked for fresh selfie + ID');
  } else if (action === 'pause_30d') {
    user.status = 'Paused';
    user.history.unshift('Paused for 30 days by admin');
  }

  const admin = getAdminClient();
  if (admin) {
    if (action === 'pause_30d') {
      await admin
        .from('profiles')
        .update({
          banned_until: new Date(
            Date.now() + 30 * 86400 * 1000
          ).toISOString(),
        })
        .eq('id', id);
    } else if (action === 'reset_verification') {
      await admin
        .from('profiles')
        .update({ verified_at: null })
        .eq('id', id);
    }
  }

  return store;
}

export async function handleVenueAction(
  id: number,
  action: 'toggle_active' | 'add_spot' | 'save',
  payload?: { spotName?: string; offerText?: string }
) {
  const store = getStore();
  const venue = store.venues.find((v) => v.id === id);
  if (!venue) return null;

  if (action === 'toggle_active') {
    venue.active = !venue.active;
  } else if (action === 'add_spot' && payload?.spotName?.trim()) {
    venue.spots.push({
      id: Date.now(),
      name: payload.spotName.trim(),
    });
  } else if (action === 'save' && payload?.offerText !== undefined) {
    venue.offerText = payload.offerText.trim() || null;
  }

  const admin = getAdminClient();
  if (admin) {
    if (action === 'toggle_active') {
      await admin
        .from('venues')
        .update({ active: venue.active })
        .eq('id', id);
    } else if (action === 'add_spot' && payload?.spotName?.trim()) {
      await admin.from('venue_spots').insert({
        venue_id: id,
        name: payload.spotName.trim(),
        active: true,
      });
    }
  }

  return store;
}

export async function handleToggleVibe(id: number) {
  const store = getStore();
  const vibe = store.vibes.find((v) => v.id === id);
  if (!vibe) return null;
  vibe.active = !vibe.active;

  const admin = getAdminClient();
  if (admin) {
    await admin.from('vibes').update({ active: vibe.active }).eq('id', id);
  }
  return store;
}

export async function handleUpdateSetting(key: string, valueInt: number) {
  const store = getStore();
  const setting = store.settings.find((s) => s.key === key);
  if (!setting) return null;
  setting.valueInt = key === 'group_size_cap' ? Math.min(5, Math.max(1, valueInt)) : valueInt;

  const admin = getAdminClient();
  if (admin) {
    await admin
      .from('app_settings')
      .update({ value: setting.valueInt })
      .eq('key', key);
  }
  return store;
}
