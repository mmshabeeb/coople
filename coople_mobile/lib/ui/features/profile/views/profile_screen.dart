import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../data/services/mock_meets_data.dart';
import '../../../core/theme/coople_theme.dart';
import '../../home/view_models/meets_view_model.dart';

class ProfileScreen extends StatefulWidget {
  final MeetsViewModel viewModel;

  const ProfileScreen({super.key, required this.viewModel});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Basic Info Controllers
  late TextEditingController _nameController;
  late TextEditingController _dobController;
  late TextEditingController _jobController;
  late TextEditingController _companyController;
  late TextEditingController _collegeController;
  late TextEditingController _degreeController;
  late TextEditingController _heightController;
  late TextEditingController _bioController;
  late TextEditingController _neighborhoodController;
  late TextEditingController _spotifyController;
  late TextEditingController _instagramController;

  // Prompts Controllers
  late List<TextEditingController> _promptResponseControllers;

  // State values
  late Gender _selectedGender;
  late String _relationshipIntent;
  late String _childrenStatus;
  late String _drinking;
  late String _smoking;
  late String _exercise;
  late String _religion;
  late String _politics;
  late bool _hideCompany;
  late bool _isIncognito;
  late bool _hideAge;
  late bool _hideDistance;
  late double _maxDistance;
  late RangeValues _ageRange;
  late Set<String> _selectedInterests;
  late Set<String> _interestedIn;
  late List<ProfileMedia> _mediaGallery;

  final List<String> _intentOptions = [
    'Long-term partner',
    'Casual dating',
    'Marriage',
    'Short-term fun',
    'New friends',
    'Figuring it out'
  ];

  final List<String> _drinkingOptions = ['Socially', 'Frequently', 'Rarely', 'Never', 'Sober'];
  final List<String> _smokingOptions = ['Never', 'Socially', 'Yes'];
  final List<String> _exerciseOptions = ['Active', 'Sometimes', 'Rarely'];
  final List<String> _childrenOptions = ['Want kids', "Don't want kids", 'Have kids', "Don't have kids", 'Open'];
  final List<String> _politicsOptions = ['Liberal', 'Moderate', 'Conservative', 'Apolitical', 'Other'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final user = widget.viewModel.currentUser;

    _nameController = TextEditingController(text: user.name);
    _dobController = TextEditingController(text: user.dateOfBirth);
    _jobController = TextEditingController(text: user.lifestyle.jobTitle);
    _companyController = TextEditingController(text: user.lifestyle.company);
    _collegeController = TextEditingController(text: user.lifestyle.college ?? 'NIT Calicut');
    _degreeController = TextEditingController(text: user.lifestyle.degree ?? 'B.Arch');
    _heightController = TextEditingController(text: (user.lifestyle.heightCm ?? 172).toString());
    _bioController = TextEditingController(text: user.bio);
    _neighborhoodController = TextEditingController(text: user.neighborhood);
    _spotifyController = TextEditingController(text: user.spotifyAnthem ?? 'Coldplay • Yellow');
    _instagramController = TextEditingController(text: user.instagramHandle ?? '@mayasen.design');

    _promptResponseControllers = user.writtenPrompts.map((p) => TextEditingController(text: p.responseText)).toList();
    if (_promptResponseControllers.length < 3) {
      while (_promptResponseControllers.length < 3) {
        _promptResponseControllers.add(TextEditingController(text: ''));
      }
    }

    _selectedGender = user.gender;
    _relationshipIntent = user.discoverySettings.relationshipIntent;
    _childrenStatus = user.lifestyle.childrenStatus;
    _drinking = user.lifestyle.drinking;
    _smoking = user.lifestyle.smoking;
    _exercise = user.lifestyle.exercise;
    _religion = user.lifestyle.religion;
    _politics = user.lifestyle.politics;
    _hideCompany = user.lifestyle.hideCompany;
    _isIncognito = user.discoverySettings.isIncognito;
    _hideAge = user.discoverySettings.hideAge;
    _hideDistance = user.discoverySettings.hideDistance;
    _maxDistance = user.discoverySettings.maxDistanceKm.toDouble();
    _ageRange = RangeValues(
      user.discoverySettings.minAgePreference.toDouble(),
      user.discoverySettings.maxAgePreference.toDouble(),
    );
    _selectedInterests = Set<String>.from(user.interests);
    _interestedIn = Set<String>.from(user.discoverySettings.interestedIn);
    _mediaGallery = List<ProfileMedia>.from(user.mediaGallery);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _dobController.dispose();
    _jobController.dispose();
    _companyController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _heightController.dispose();
    _bioController.dispose();
    _neighborhoodController.dispose();
    _spotifyController.dispose();
    _instagramController.dispose();
    for (var c in _promptResponseControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _saveProfile() {
    final dob = _dobController.text.trim();
    final updatedPrompts = [
      ProfilePrompt(
        promptId: 'prompt_1',
        promptQuestion: 'A shower thought I recently had',
        responseText: _promptResponseControllers[0].text.trim(),
      ),
      ProfilePrompt(
        promptId: 'prompt_2',
        promptQuestion: 'Best travel story',
        responseText: _promptResponseControllers[1].text.trim(),
      ),
      ProfilePrompt(
        promptId: 'prompt_3',
        promptQuestion: 'Together we could...',
        responseText: _promptResponseControllers[2].text.trim(),
      ),
    ];

    final updatedLifestyle = widget.viewModel.currentUser.lifestyle.copyWith(
      heightCm: int.tryParse(_heightController.text.trim()) ?? 172,
      jobTitle: _jobController.text.trim(),
      company: _companyController.text.trim(),
      hideCompany: _hideCompany,
      college: _collegeController.text.trim(),
      degree: _degreeController.text.trim(),
      childrenStatus: _childrenStatus,
      drinking: _drinking,
      smoking: _smoking,
      exercise: _exercise,
      religion: _religion,
      politics: _politics,
      zodiacSign: calculateZodiacSign(dob),
    );

    final updatedDiscovery = widget.viewModel.currentUser.discoverySettings.copyWith(
      interestedIn: _interestedIn.toList(),
      maxDistanceKm: _maxDistance.round(),
      minAgePreference: _ageRange.start.round(),
      maxAgePreference: _ageRange.end.round(),
      relationshipIntent: _relationshipIntent,
      isIncognito: _isIncognito,
      hideAge: _hideAge,
      hideDistance: _hideDistance,
    );

    final updated = widget.viewModel.currentUser.copyWith(
      name: _nameController.text.trim(),
      dateOfBirth: dob,
      gender: _selectedGender,
      occupation: _jobController.text.trim(),
      bio: _bioController.text.trim(),
      neighborhood: _neighborhoodController.text.trim(),
      interests: _selectedInterests.toList(),
      writtenPrompts: updatedPrompts,
      lifestyle: updatedLifestyle,
      discoverySettings: updatedDiscovery,
      spotifyAnthem: _spotifyController.text.trim(),
      instagramHandle: _instagramController.text.trim(),
      mediaGallery: _mediaGallery,
    );

    widget.viewModel.updateUserProfile(updated);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: CoopleTheme.bgCard,
        content: Text(
          '✨ Dating profile & discovery filters updated!',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.viewModel.currentUser;
    final dynamicAge = calculateAgeFromDob(_dobController.text.trim());
    final dynamicZodiac = calculateZodiacSign(_dobController.text.trim());

    return Scaffold(
      backgroundColor: CoopleTheme.bgDark,
      appBar: AppBar(
        backgroundColor: CoopleTheme.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dating & Social Profile',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              '${user.verificationStatus.toUpperCase()} • TRUST SCORE ${user.trustScore}/100',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF10B981),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.check, size: 16, color: CoopleTheme.pink),
              label: Text(
                'Save',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: CoopleTheme.pink,
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: CoopleTheme.pink,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: CoopleTheme.textMuted,
          labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Visuals & Prompts'),
            Tab(text: 'Bio & Lifestyle'),
            Tab(text: 'Filters & Privacy'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVisualsAndPromptsTab(user),
          _buildBioAndLifestyleTab(dynamicAge, dynamicZodiac),
          _buildFiltersAndPrivacyTab(),
        ],
      ),
    );
  }

  // TAB 1: VISUALS, MEDIA GALLERY & PROMPTS
  Widget _buildVisualsAndPromptsTab(UserProfile user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Media Gallery
          _buildSectionHeader(
            title: 'Media Gallery (3–6 Photos & Videos)',
            subtitle: 'First image is your primary avatar seen at micro-proximity.',
          ),
          const SizedBox(height: 12),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final media = index < _mediaGallery.length ? _mediaGallery[index] : null;
              final isPrimary = index == 0;

              return Container(
                decoration: BoxDecoration(
                  color: CoopleTheme.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isPrimary ? CoopleTheme.pink : Colors.white.withValues(alpha: 0.1),
                    width: isPrimary ? 2 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (media != null)
                      Image.network(
                        media.mediaUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Center(
                          child: Icon(Icons.photo, color: Colors.white.withValues(alpha: 0.3), size: 36),
                        ),
                      )
                    else
                      Center(
                        child: Icon(Icons.add_photo_alternate, color: CoopleTheme.pink.withValues(alpha: 0.6), size: 32),
                      ),
                    if (isPrimary)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: CoopleTheme.pink,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'PRIMARY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    if (media?.caption != null)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          color: Colors.black.withValues(alpha: 0.65),
                          child: Text(
                            media!.caption!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          // Section: Voice Prompt
          _buildSectionHeader(
            title: 'Voice Prompt',
            subtitle: 'Hear how matches sound before the physical lockout buffer.',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CoopleTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CoopleTheme.purple.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: CoopleTheme.purple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.voicePrompt?.promptQuestion ?? 'How to pronounce my name & what I am seeking',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '0:18s • Audio Clip Recorded',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: CoopleTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Section: Written Prompts
          _buildSectionHeader(
            title: 'Conversation Starters & Prompts',
            subtitle: 'Icebreaker prompts used during the in-person 15-min digital lockout.',
          ),
          const SizedBox(height: 12),

          _buildPromptCard(
            question: 'A shower thought I recently had',
            controller: _promptResponseControllers[0],
            hint: 'Share a quirky observation or lighthearted thought...',
          ),
          const SizedBox(height: 14),
          _buildPromptCard(
            question: 'Best travel story',
            controller: _promptResponseControllers[1],
            hint: 'Tell matches about an unforgettable journey...',
          ),
          const SizedBox(height: 14),
          _buildPromptCard(
            question: 'Together we could...',
            controller: _promptResponseControllers[2],
            hint: 'What kind of experiences do you want to share?',
          ),

          const SizedBox(height: 28),

          // Section: Connected Integrations
          _buildSectionHeader(
            title: 'Connected Integrations',
            subtitle: 'Anthem & social integration previews.',
          ),
          const SizedBox(height: 10),
          _buildTextField(
            controller: _spotifyController,
            label: 'Spotify Anthem Track',
            hint: 'e.g. Coldplay • Yellow',
            prefixIcon: Icons.music_note,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _instagramController,
            label: 'Instagram Handle',
            hint: 'e.g. @mayasen.design',
            prefixIcon: Icons.camera_alt_outlined,
          ),
        ],
      ),
    );
  }

  // TAB 2: BIO, IDENTITY & LIFESTYLE ATTRIBUTES
  Widget _buildBioAndLifestyleTab(int dynamicAge, String dynamicZodiac) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Core Identity Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  CoopleTheme.purple.withValues(alpha: 0.2),
                  CoopleTheme.pink.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CoopleTheme.pink.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _nameController.text.trim().isEmpty ? 'Your Name' : _nameController.text.trim(),
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$dynamicAge',
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w400, color: CoopleTheme.textMuted),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.verified, color: Color(0xFF10B981), size: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Zodiac: $dynamicZodiac • DOB: ${_dobController.text.trim()} (Age calculated dynamically)',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFFC084FC)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionHeader(title: 'Basic Identity', subtitle: 'Public moniker and private birth date.'),
          const SizedBox(height: 10),
          _buildTextField(
            controller: _nameController,
            label: 'Display Name (First name / moniker only)',
            hint: 'e.g. Maya',
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _dobController,
            label: 'Date of Birth (YYYY-MM-DD)',
            hint: '1998-08-28 (Used for dynamic age calculation; never displayed)',
            onChanged: (val) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _neighborhoodController,
            label: 'Display Location (Neighborhood & City)',
            hint: 'e.g. Beach Road, Kozhikode',
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _bioController,
            label: 'Bio & Icebreaker',
            hint: 'Brief summary of what brings you to Coople...',
            maxLines: 3,
          ),

          const SizedBox(height: 24),

          // Gender selection
          _buildSectionHeader(
            title: 'Gender Identity',
            subtitle: 'Used for 50/50 Group Balancing & Quotas.',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildGenderRadio(gender: Gender.female, label: 'Female ♀', color: const Color(0xFFF472B6)),
              const SizedBox(width: 10),
              _buildGenderRadio(gender: Gender.male, label: 'Male ♂', color: const Color(0xFF60A5FA)),
              const SizedBox(width: 10),
              _buildGenderRadio(gender: Gender.other, label: 'Other ⚧', color: const Color(0xFFA78BFA)),
            ],
          ),

          const SizedBox(height: 28),

          // Lifestyle & Personality Attributes
          _buildSectionHeader(
            title: 'Personality & Lifestyle Attributes',
            subtitle: 'Filterable compatibility characteristics.',
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _heightController,
                  label: 'Height (cm)',
                  hint: '172',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown(
                  label: 'Relationship Intent',
                  value: _relationshipIntent,
                  items: _intentOptions,
                  onChanged: (val) => setState(() => _relationshipIntent = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _jobController,
                  label: 'Job Title',
                  hint: 'e.g. Lead UX Designer',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _companyController,
                  label: 'Company',
                  hint: 'e.g. Studio Craft',
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Hide company name on profile', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white)),
            value: _hideCompany,
            activeColor: CoopleTheme.pink,
            onChanged: (val) => setState(() => _hideCompany = val),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _collegeController,
                  label: 'College / University',
                  hint: 'e.g. NIT Calicut',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _degreeController,
                  label: 'Degree',
                  hint: 'e.g. B.Arch',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Habits dropdowns
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  label: 'Drinking',
                  value: _drinking,
                  items: _drinkingOptions,
                  onChanged: (val) => setState(() => _drinking = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown(
                  label: 'Smoking',
                  value: _smoking,
                  items: _smokingOptions,
                  onChanged: (val) => setState(() => _smoking = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  label: 'Exercise',
                  value: _exercise,
                  items: _exerciseOptions,
                  onChanged: (val) => setState(() => _exercise = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown(
                  label: 'Family Plans',
                  value: _childrenStatus,
                  items: _childrenOptions,
                  onChanged: (val) => setState(() => _childrenStatus = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  label: 'Politics',
                  value: _politics,
                  items: _politicsOptions,
                  onChanged: (val) => setState(() => _politics = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: TextEditingController(text: _religion),
                  label: 'Religion / Values',
                  hint: 'e.g. Spiritual',
                  onChanged: (val) => _religion = val,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Interests chips
          _buildSectionHeader(
            title: 'Interest Badges / Tags (5–10 items)',
            subtitle: 'Selected tags enhance match calculations with in-venue meets.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MockMeetsData.allAvailableInterests.map((interest) {
              final isSelected = _selectedInterests.contains(interest);
              return FilterChip(
                label: Text(interest),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedInterests.add(interest);
                    } else {
                      _selectedInterests.remove(interest);
                    }
                  });
                },
                selectedColor: CoopleTheme.pink.withValues(alpha: 0.3),
                checkmarkColor: CoopleTheme.pink,
                backgroundColor: CoopleTheme.bgCard,
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : CoopleTheme.textMuted,
                ),
                side: BorderSide(
                  color: isSelected ? CoopleTheme.pink : Colors.white.withValues(alpha: 0.1),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // TAB 3: DISCOVERY FILTERS & PRIVACY CONTROLS
  Widget _buildFiltersAndPrivacyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'Show Me / Interested In',
            subtitle: 'Gender preferences for matches and groups.',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: ['Men', 'Women', 'Everyone', 'Non-binary'].map((genderOption) {
              final isSelected = _interestedIn.contains(genderOption);
              return FilterChip(
                label: Text(genderOption),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _interestedIn.add(genderOption);
                    } else {
                      if (_interestedIn.length > 1) {
                        _interestedIn.remove(genderOption);
                      }
                    }
                  });
                },
                selectedColor: CoopleTheme.purple.withValues(alpha: 0.35),
                checkmarkColor: CoopleTheme.purple,
                backgroundColor: CoopleTheme.bgCard,
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : CoopleTheme.textMuted,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 28),

          _buildSectionHeader(
            title: 'Max Proximity Distance: ${_maxDistance.round()} km',
            subtitle: 'Only notify me of meets within this radius.',
          ),
          Slider(
            value: _maxDistance,
            min: 5,
            max: 100,
            divisions: 19,
            activeColor: CoopleTheme.pink,
            inactiveColor: Colors.white.withValues(alpha: 0.1),
            label: '${_maxDistance.round()} km',
            onChanged: (val) => setState(() => _maxDistance = val),
          ),

          const SizedBox(height: 28),

          _buildSectionHeader(
            title: 'Age Range Preference: ${_ageRange.start.round()} – ${_ageRange.end.round()}',
            subtitle: 'Target age bracket for 1-on-1 and group rendezvous.',
          ),
          RangeSlider(
            values: _ageRange,
            min: 18,
            max: 50,
            divisions: 32,
            activeColor: CoopleTheme.purple,
            inactiveColor: Colors.white.withValues(alpha: 0.1),
            labels: RangeLabels('${_ageRange.start.round()}', '${_ageRange.end.round()}'),
            onChanged: (vals) => setState(() => _ageRange = vals),
          ),

          const SizedBox(height: 28),

          _buildSectionHeader(
            title: 'Privacy & Display Controls',
            subtitle: 'Granular controls over visibility and status.',
          ),
          const SizedBox(height: 10),

          Container(
            decoration: BoxDecoration(
              color: CoopleTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Ghost / Incognito Mode', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  subtitle: Text('Only visible to people you have mutual meets with.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: CoopleTheme.textMuted)),
                  value: _isIncognito,
                  activeColor: CoopleTheme.pink,
                  onChanged: (val) => setState(() => _isIncognito = val),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                SwitchListTile(
                  title: Text('Hide Age', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  subtitle: Text('Do not show your calculated age on public cards.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: CoopleTheme.textMuted)),
                  value: _hideAge,
                  activeColor: CoopleTheme.pink,
                  onChanged: (val) => setState(() => _hideAge = val),
                ),
                Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                SwitchListTile(
                  title: Text('Hide Distance', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  subtitle: Text('Show venue name only, without exact kilometer distance.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: CoopleTheme.textMuted)),
                  value: _hideDistance,
                  activeColor: CoopleTheme.pink,
                  onChanged: (val) => setState(() => _hideDistance = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widgets
  Widget _buildSectionHeader({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: CoopleTheme.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPromptCard({
    required String question,
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CoopleTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: CoopleTheme.pink,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            maxLength: 250,
            maxLines: 3,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: CoopleTheme.textMuted),
              border: InputBorder.none,
              counterStyle: GoogleFonts.plusJakartaSans(fontSize: 10, color: CoopleTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    IconData? prefixIcon,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: CoopleTheme.textMuted),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: CoopleTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
            onChanged: onChanged,
            decoration: InputDecoration(
              prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: CoopleTheme.textMuted, size: 18) : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: CoopleTheme.textMuted),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: CoopleTheme.textMuted),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: CoopleTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: items.contains(value) ? value : items.first,
              dropdownColor: CoopleTheme.bgCard,
              icon: const Icon(Icons.keyboard_arrow_down, color: CoopleTheme.textMuted),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderRadio({
    required Gender gender,
    required String label,
    required Color color,
  }) {
    final isSelected = _selectedGender == gender;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGender = gender),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.2) : CoopleTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.white.withValues(alpha: 0.1),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : CoopleTheme.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
