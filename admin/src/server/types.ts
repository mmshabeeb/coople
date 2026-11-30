export type PeriodKey = 'today' | 'week' | '30d';

export interface SignupDay {
  day: string;
  men: number;
  women: number;
}

export interface FunnelStep {
  label: string;
  count: number;
  pct: number;
}

export interface SpotWeekRow {
  venueId: number;
  spot: string;
  meetups: number;
  filledPct: number;
  noShows: number;
  matches: number;
  partnerText: string;
}

export interface ReportItem {
  id: string;
  urgent: boolean;
  ago: string;
  status: 'Open' | 'Closed';
  title: string;
  meetupLine: string;
  reportedAtText: string;
  reportedPerson: {
    userId: string;
    name: string;
    age: number;
    meta: string;
  };
  reportedBy: {
    name: string;
    age: number;
  };
  whatTheyWrote: string;
  timeline: string[];
  actionTaken?: string;
}

export interface VerificationItem {
  id: string;
  userId: string;
  name: string;
  age: number;
  flag: string;
  flagTone: 'amber' | 'pink';
  photoScores: number[];
  idCheck: string;
  genderOnId: string;
  ageFromId: string;
  videoUrl?: string | null;
  selfieImages?: { label: string; url: string }[];
  challenges?: string | null;
  status: 'pending' | 'approved' | 'retry' | 'rejected';
}

export interface MeetupItem {
  id: string;
  when: string;
  meetupLabel: string;
  sizeTag: string;
  spot: string;
  men: string;
  women: string;
  status: 'Full' | 'Open' | 'Cut-off in 3 h' | 'Live' | 'Done' | 'Cancelled';
  host: string;
  bucket: 'upcoming' | 'live' | 'at_risk' | 'past';
}

export interface UserItem {
  id: string;
  initial: string;
  name: string;
  gender: string;
  age: number;
  joined: string;
  verified: 'Yes' | 'Pending';
  meetups: number;
  noShows: number;
  strikes: number;
  status: 'Active' | 'Under review' | 'Paused' | 'Not verified';
  history: string[];
}

export interface VenueSpotItem {
  id: number;
  name: string;
}

export interface VenueItem {
  id: number;
  name: string;
  type: string;
  area: string;
  isPartner: boolean;
  pinCount: number;
  pinX: number; // % 0-100
  pinY: number; // % 0-100
  spots: VenueSpotItem[];
  offerText: string | null;
  allowedVibes: string[];
  meetupsPerWeek: number;
  followers: number;
  safetyReports: number;
  active: boolean;
}

export interface VibeItem {
  id: number;
  color: string;
  name: string;
  venueTypes: string;
  sizes: string;
  timeWindow: string;
  meetupsPerWeek: number;
  active: boolean;
}

export interface InterestItem {
  id: number;
  category: string;
  name: string;
  active: boolean;
}

export interface PresetItem {
  code: string;
  text: string;
  senderRole: string;
  needsZone: boolean;
}

export interface AppSettingItem {
  key: string;
  valueInt: number;
  description: string;
}

export interface AdminSnapshot {
  connectedToSupabase: boolean;
  dashboardByPeriod: Record<
    PeriodKey,
    {
      kicker: string;
      urgentReports: number;
      oldestUrgentNote: string;
      verificationQueue: number;
      manualLookNote: string;
      atCutoff3h: number;
      atCutoffNote: string;
      accountsPaused: number;
      accountsPausedNote: string;
      meetupsPublished: number;
      meetupsDelta: string;
      meetupsSplit: string;
      fillRatePct: number;
      fillRateDelta: string;
      noShowRatePct: number;
      noShowDelta: string;
      mutualMatches: number;
      mutualDelta: string;
      matchesPerMeetup: string;
      couponsUsed: number;
      couponsIssuedNote: string;
      signups: SignupDay[];
      totalMenSignups: number;
      totalWomenSignups: number;
      menPerWomanRatio: string;
      funnel: FunnelStep[];
      funnelNote: string;
    }
  >;
  spotsThisWeek: SpotWeekRow[];
  reports: ReportItem[];
  verifications: VerificationItem[];
  meetups: MeetupItem[];
  users: UserItem[];
  venues: VenueItem[];
  vibes: VibeItem[];
  interests: InterestItem[];
  presets: PresetItem[];
  settings: AppSettingItem[];
  autoPassedToday: number;
}
