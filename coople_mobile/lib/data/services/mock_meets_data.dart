import '../../domain/models/user_profile.dart';
import '../../domain/models/meet_model.dart';

class MockMeetsData {
  static final UserProfile defaultCurrentUser = UserProfile(
    id: 'usr_maya_sen_001',
    accountId: 'acc_uuid_8192a0b1',
    phoneNumber: '+91 98470 12345',
    email: 'maya.sen@design.co',
    oauthProvider: 'Apple',
    dateOfBirth: '1998-08-28', // Dynamic 26, Virgo ♍
    verificationStatus: 'verified',
    hasPhoneVerified: true,
    hasIdCheckBadge: true,
    name: 'Maya Sen',
    gender: Gender.female,
    genderIdentity: 'Woman',
    occupation: 'Lead UX Designer',
    bio: 'Avid coffee seeker, vinyl record collector, and weekend runner.',
    neighborhood: 'Beach Road, Kozhikode',
    city: 'Kozhikode',
    avatarUrl: 'assets/images/coople_logo.png',
    mediaGallery: const [
      ProfileMedia(
        mediaUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
        orderIndex: 0,
        isPrimary: true,
        caption: 'Pour-over coffee sessions at HugaMug ☕',
      ),
      ProfileMedia(
        mediaUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=500&auto=format&fit=crop&q=80',
        orderIndex: 1,
        caption: 'Sunset run on Calicut beach walkway 🌅',
      ),
      ProfileMedia(
        mediaUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=500&auto=format&fit=crop&q=80',
        orderIndex: 2,
        caption: 'Sketching minimalist architecture models 📐',
      ),
      ProfileMedia(
        mediaUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500&auto=format&fit=crop&q=80',
        orderIndex: 3,
        caption: 'Vinyl store discoveries in town 🎶',
      ),
    ],
    voicePrompt: const VoicePrompt(
      promptQuestion: 'How to pronounce my name & what I am seeking',
      audioUrl: 'https://assets.coople.app/audio/maya_intro.aac',
      durationSeconds: 18,
    ),
    writtenPrompts: const [
      ProfilePrompt(
        promptId: 'prompt_1',
        promptQuestion: 'A shower thought I recently had',
        responseText: 'People who judge others by their coffee orders probably haven’t tried a great light roast yet.',
      ),
      ProfilePrompt(
        promptId: 'prompt_2',
        promptQuestion: 'Best travel story',
        responseText: 'Solo road trip through Thamarassery Churam during peak monsoon mist with zero navigation.',
      ),
      ProfilePrompt(
        promptId: 'prompt_3',
        promptQuestion: 'Together we could...',
        responseText: 'Explore hidden specialty cafes, hunt vintage vinyl, and discuss cinema classics at Palaxi.',
      ),
    ],
    lifestyle: const LifestyleAttributes(
      heightCm: 172,
      jobTitle: 'Lead UX Designer',
      company: 'Studio Craft',
      hideCompany: false,
      college: 'NIT Calicut',
      degree: 'B.Arch',
      childrenStatus: 'Open',
      drinking: 'Socially',
      smoking: 'Never',
      exercise: 'Active',
      religion: 'Spiritual',
      politics: 'Moderate',
      zodiacSign: 'Virgo ♍',
    ),
    discoverySettings: const DiscoverySettings(
      interestedIn: ['Men'],
      maxDistanceKm: 25,
      minAgePreference: 24,
      maxAgePreference: 32,
      relationshipIntent: 'Long-term partner',
      isIncognito: false,
      hideAge: false,
      hideDistance: false,
    ),
    interests: [
      'Specialty Coffee',
      'Morning Walks',
      'Cinema Enthusiasts',
      'Indie Music',
      'Art & Design',
      'Casual Banter',
    ],
    languagesSpoken: ['English', 'Malayalam', 'Hindi'],
    spotifyAnthem: 'Coldplay • Yellow',
    instagramHandle: '@mayasen.design',
    preferredFormats: [
      '1 on 1 Meet',
      '2 Male + 2 Female',
      'Equal M/F Group',
    ],
    isVerified: true,
    trustScore: 98,
  );

  static final List<String> allAvailableInterests = [
    'Specialty Coffee',
    'Morning Walks',
    'Late Night Drives',
    'Cinema Enthusiasts',
    'Indie Music',
    'Art & Design',
    'Casual Banter',
    'Sea Breeze',
    'Fitness & Running',
    'Deep Conversations',
    'Malayalam & Sci-Fi',
    'Foodie & Street Eats',
    'Book Exchange',
    'Tech & Startups',
    'Photography',
  ];

  static final List<String> popularSpotsCalicut = [
    'HugaMug Cafe, PT Usha Road',
    'Calicut Beach Promenade (Lions Park)',
    'Palaxi Cinemas, HiLITE Mall',
    'Thondayad Bypass Scenic Drive',
    'The Roastery & Artisan Lab',
    'Third Wave Lounge, Mavoor Road',
    'Beyondburg Inc, Beach Road',
  ];

  static List<Meet> getInitialMeets() {
    return [
      // 1. Coffee @ HugaMug (1 on 1)
      const Meet(
        id: 'meet_hugamug_001',
        title: 'Coffee @ HugaMug',
        purpose:
            'Looking for someone to talk design, music, and try their single-origin aeropress brews.',
        category: 'Coffee & Chill',
        spotName: 'HugaMug Cafe',
        spotAddress: 'PT Usha Road, Near 4th Gate, Kozhikode',
        distanceKm: 1.4,
        scheduledTime: 'Today • 5:30 PM – 7:00 PM',
        format: MeetFormat.oneOnOne,
        maleCapacity: 1,
        femaleCapacity: 1,
        attendees: [
          MeetAttendee(
            userId: 'usr_leo_002',
            name: 'Leo Varma',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: true,
            age: 28,
          ),
        ],
        requiredInterests: [
          'Specialty Coffee',
          'Casual Banter',
          'Art & Design',
        ],
        perkBadge: '15% Off Single-Origin Pour Overs',
        host: MeetAttendee(
          userId: 'usr_leo_002',
          name: 'Leo Varma',
          gender: Gender.male,
          avatarUrl: 'assets/images/coople_logo.png',
          isHost: true,
          age: 28,
        ),
      ),

      // 2. Morning Walk at Calicut Beach (2 Male + 2 Female)
      const Meet(
        id: 'meet_beachwalk_002',
        title: 'Morning Walk at Calicut Beach',
        purpose:
            'Brisk seaside morning walk from South Pier to Lions Park followed by tender coconut.',
        category: 'Outdoors & Fitness',
        spotName: 'Calicut Beach Promenade',
        spotAddress: 'Beach Road, Near Gandhi Statue, Kozhikode',
        distanceKm: 2.1,
        scheduledTime: 'Tomorrow • 6:30 AM – 7:45 AM',
        format: MeetFormat.twoMaleTwoFemale,
        maleCapacity: 2,
        femaleCapacity: 2,
        attendees: [
          MeetAttendee(
            userId: 'usr_rohan_003',
            name: 'Rohan Kapoor',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: true,
            age: 27,
          ),
          MeetAttendee(
            userId: 'usr_aisha_004',
            name: 'Aisha Khan',
            gender: Gender.female,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 25,
          ),
        ],
        requiredInterests: [
          'Morning Walks',
          'Sea Breeze',
          'Fitness & Running',
        ],
        perkBadge: 'Free Coconut Water & Lemon Tea',
        host: MeetAttendee(
          userId: 'usr_rohan_003',
          name: 'Rohan Kapoor',
          gender: Gender.male,
          avatarUrl: 'assets/images/coople_logo.png',
          isHost: true,
          age: 27,
        ),
      ),

      // 3. Late Night Drive (2 Male + 2 Female)
      const Meet(
        id: 'meet_drive_003',
        title: 'Drive at Late Night',
        purpose:
            'Cruising through Thondayad bypass with indie ambient playlist and tea stop.',
        category: 'Night Owls & Music',
        spotName: 'Thondayad Bypass Scenic Stretch',
        spotAddress: 'Thondayad Junction towards Cyberpark Corridor',
        distanceKm: 3.2,
        scheduledTime: 'Tonight • 10:45 PM – 12:15 AM',
        format: MeetFormat.twoMaleTwoFemale,
        maleCapacity: 2,
        femaleCapacity: 2,
        attendees: [
          MeetAttendee(
            userId: 'usr_kabir_005',
            name: 'Kabir Mehta',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: true,
            age: 26,
          ),
          MeetAttendee(
            userId: 'usr_meera_006',
            name: 'Meera Nair',
            gender: Gender.female,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 24,
          ),
          MeetAttendee(
            userId: 'usr_vikram_007',
            name: 'Vikram Das',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 27,
          ),
        ],
        requiredInterests: [
          'Late Night Drives',
          'Indie Music',
          'Deep Conversations',
        ],
        perkBadge: 'Free Midnight Cold Brew at Pit Stop',
        host: MeetAttendee(
          userId: 'usr_kabir_005',
          name: 'Kabir Mehta',
          gender: Gender.male,
          avatarUrl: 'assets/images/coople_logo.png',
          isHost: true,
          age: 26,
        ),
      ),

      // 4. Movie at Palaxi (Equal Group 3M + 3F)
      const Meet(
        id: 'meet_palaxi_004',
        title: 'Movie at Palaxi',
        purpose:
            'Watching the latest release in Dolby Atmos at Palaxi, followed by dinner discussion.',
        category: 'Cinema & Entertainment',
        spotName: 'Palaxi Cinemas, HiLITE Mall',
        spotAddress: 'HiLITE City, NH 66 Bypass, Kozhikode',
        distanceKm: 4.5,
        scheduledTime: 'Saturday • 6:00 PM – 9:30 PM',
        format: MeetFormat.equalGroup,
        maleCapacity: 3,
        femaleCapacity: 3,
        attendees: [
          MeetAttendee(
            userId: 'usr_ananya_008',
            name: 'Ananya Pillai',
            gender: Gender.female,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: true,
            age: 25,
          ),
          MeetAttendee(
            userId: 'usr_arjun_009',
            name: 'Arjun Nambiar',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 26,
          ),
          MeetAttendee(
            userId: 'usr_neha_010',
            name: 'Neha Roy',
            gender: Gender.female,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 24,
          ),
          MeetAttendee(
            userId: 'usr_farhan_011',
            name: 'Farhan Ali',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: false,
            age: 28,
          ),
        ],
        requiredInterests: [
          'Cinema Enthusiasts',
          'Malayalam & Sci-Fi',
          'Casual Banter',
        ],
        perkBadge: '20% Off Gourmet Popcorn & Beverage Combo',
        host: MeetAttendee(
          userId: 'usr_ananya_008',
          name: 'Ananya Pillai',
          gender: Gender.female,
          avatarUrl: 'assets/images/coople_logo.png',
          isHost: true,
          age: 25,
        ),
      ),
    ];
  }
}
