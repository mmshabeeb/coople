import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../domain/models/meet_model.dart';
import '../../../core/theme/coople_theme.dart';
import '../view_models/meets_view_model.dart';
import '../../../../data/services/mock_meets_data.dart';

class CreateMeetSheet extends StatefulWidget {
  final MeetsViewModel viewModel;

  const CreateMeetSheet({super.key, required this.viewModel});

  @override
  State<CreateMeetSheet> createState() => _CreateMeetSheetState();
}

class _CreateMeetSheetState extends State<CreateMeetSheet> {
  MeetFormat _selectedFormat = MeetFormat.oneOnOne;
  int _equalGroupCapacityPerGender = 3; // for Group meet (3M + 3F)

  // Suggestion presets
  final List<Map<String, dynamic>> _presets = [
    {
      'title': 'Coffee @ HugaMug',
      'purpose':
          'Try single-origin pour overs and talk art, design & tech in an intimate setting.',
      'category': 'Coffee & Chill',
      'spotName': 'HugaMug Cafe',
      'spotAddress': 'PT Usha Road, Near 4th Gate, Calicut',
      'distanceKm': 1.4,
      'time': 'Today • 5:30 PM – 7:00 PM',
      'format': MeetFormat.oneOnOne,
      'interests': ['Specialty Coffee', 'Casual Banter', 'Art & Design'],
      'perk': '15% Off Single-Origin Pour Overs',
    },
    {
      'title': 'Morning Walk at Calicut Beach',
      'purpose':
          'Brisk morning walk along the waves followed by fresh tender coconut & lemon tea.',
      'category': 'Outdoors & Fitness',
      'spotName': 'Calicut Beach Promenade',
      'spotAddress': 'Beach Road, Near Gandhi Statue, Calicut',
      'distanceKm': 2.1,
      'time': 'Tomorrow • 6:30 AM – 7:45 AM',
      'format': MeetFormat.twoMaleTwoFemale,
      'interests': ['Morning Walks', 'Sea Breeze', 'Fitness & Running'],
      'perk': 'Free Coconut Water & Lemon Tea',
    },
    {
      'title': 'Drive at Late Night',
      'purpose':
          'Late night scenic drive down the bypass with ambient synth music and tea stop.',
      'category': 'Night Owls & Music',
      'spotName': 'Thondayad Bypass Scenic Stretch',
      'spotAddress': 'Thondayad Junction towards Cyberpark Corridor',
      'distanceKm': 3.2,
      'time': 'Tonight • 10:45 PM – 12:15 AM',
      'format': MeetFormat.twoMaleTwoFemale,
      'interests': ['Late Night Drives', 'Indie Music', 'Deep Conversations'],
      'perk': 'Free Midnight Cold Brew at Pit Stop',
    },
    {
      'title': 'Movie at Palaxi',
      'purpose':
          'Watch the latest release in Dolby Atmos at Palaxi Cinemas, followed by foodie banter.',
      'category': 'Cinema & Entertainment',
      'spotName': 'Palaxi Cinemas, HiLITE Mall',
      'spotAddress': 'HiLITE City, NH 66 Bypass, Kozhikode',
      'distanceKm': 4.5,
      'time': 'Saturday • 6:00 PM – 9:30 PM',
      'format': MeetFormat.equalGroup,
      'interests': ['Cinema Enthusiasts', 'Malayalam & Sci-Fi', 'Casual Banter'],
      'perk': '20% Off Popcorn Combo',
    },
  ];

  late TextEditingController _titleController;
  late TextEditingController _purposeController;
  late TextEditingController _spotNameController;
  late TextEditingController _spotAddressController;
  late TextEditingController _timeController;
  String _selectedCategory = 'Coffee & Chill';
  final Set<String> _selectedInterests = {
    'Specialty Coffee',
    'Casual Banter',
  };

  @override
  void initState() {
    super.initState();
    // Default prefill using preset 0 (Coffee @ HugaMug)
    final preset = _presets[0];
    _titleController = TextEditingController(text: preset['title']);
    _purposeController = TextEditingController(text: preset['purpose']);
    _spotNameController = TextEditingController(text: preset['spotName']);
    _spotAddressController = TextEditingController(text: preset['spotAddress']);
    _timeController = TextEditingController(text: preset['time']);
  }

  void _applyPreset(Map<String, dynamic> preset) {
    setState(() {
      _titleController.text = preset['title'];
      _purposeController.text = preset['purpose'];
      _spotNameController.text = preset['spotName'];
      _spotAddressController.text = preset['spotAddress'];
      _timeController.text = preset['time'];
      _selectedCategory = preset['category'];
      _selectedFormat = preset['format'];
      _selectedInterests.clear();
      _selectedInterests.addAll(List<String>.from(preset['interests']));
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _purposeController.dispose();
    _spotNameController.dispose();
    _spotAddressController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: CoopleTheme.bgCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Text(
                'Create a New Meet',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Text(
            'Meet in real life first • Digital unlock happens after in-person encounter',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: CoopleTheme.textMuted,
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SECTION 1: FORMAT SELECTION
                  _buildSectionHeader(
                      '1. Select Meet Format & Gender Proportion'),
                  const SizedBox(height: 8),

                  // 3 format options
                  _buildFormatOption(
                    format: MeetFormat.oneOnOne,
                    title: '1 on 1 Meet',
                    subtitle: '1 Male + 1 Female private encounter',
                    icon: '👥',
                  ),
                  const SizedBox(height: 8),
                  _buildFormatOption(
                    format: MeetFormat.twoMaleTwoFemale,
                    title: '2 Male 2 Female Meet',
                    subtitle: 'Double Date / 4-person quad rendezvous',
                    icon: '👫👫',
                  ),
                  const SizedBox(height: 8),
                  _buildFormatOption(
                    format: MeetFormat.equalGroup,
                    title: 'Equal Group Meet',
                    subtitle:
                        'Equal male and female proportion (${_equalGroupCapacityPerGender}M + ${_equalGroupCapacityPerGender}F)',
                    icon: '🎉',
                  ),

                  // If equal group chosen, show stepper for group size
                  if (_selectedFormat == MeetFormat.equalGroup) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: CoopleTheme.purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: CoopleTheme.purple.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Proportion: $_equalGroupCapacityPerGender Men + $_equalGroupCapacityPerGender Women (${_equalGroupCapacityPerGender * 2} Total)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.white70, size: 20),
                            onPressed: _equalGroupCapacityPerGender > 2
                                ? () => setState(
                                    () => _equalGroupCapacityPerGender--)
                                : null,
                          ),
                          Text(
                            '$_equalGroupCapacityPerGender:$_equalGroupCapacityPerGender',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: CoopleTheme.pink,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline,
                                color: Colors.white70, size: 20),
                            onPressed: _equalGroupCapacityPerGender < 6
                                ? () => setState(
                                    () => _equalGroupCapacityPerGender++)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // SECTION 2: SMART SUGGESTIONS
                  _buildSectionHeader('2. Quick Idea Presets or Custom'),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 94,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _presets.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final p = _presets[index];
                        final isSelected = _titleController.text == p['title'];
                        return InkWell(
                          onTap: () => _applyPreset(p),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 170,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? CoopleTheme.pink.withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? CoopleTheme.pink
                                    : Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p['title'],
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p['spotName'],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: CoopleTheme.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Spacer(),
                                Text(
                                  'Tap to load',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: CoopleTheme.pink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 3: EVENT NAME & PURPOSE
                  _buildSectionHeader('3. Event Title & Purpose'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _titleController,
                    label: 'Meet Title',
                    hint: 'e.g. Coffee @ HugaMug',
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _purposeController,
                    label: 'Purpose & Description',
                    hint: 'Describe what you plan to do or discuss...',
                    maxLines: 2,
                  ),

                  const SizedBox(height: 20),

                  // SECTION 4: SPOT & LOCATION
                  _buildSectionHeader('4. Spot & Location (Calicut)'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _spotNameController,
                    label: 'Spot / Cafe / Venue Name',
                    hint: 'e.g. HugaMug, Calicut Beach, Palaxi',
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _spotAddressController,
                    label: 'Specific Address / Meeting Point',
                    hint: 'e.g. PT Usha Road, Near 4th Gate',
                  ),

                  const SizedBox(height: 20),

                  // SECTION 5: SCHEDULED TIME
                  _buildSectionHeader('5. Scheduled Time Window'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _timeController,
                    label: 'Date & Time',
                    hint: 'e.g. Today • 5:30 PM – 7:00 PM',
                  ),

                  const SizedBox(height: 20),

                  // SECTION 6: INTERESTS & VIBE TAGS FOR MATCHING
                  _buildSectionHeader(
                      '6. Target Interests (For Matching Algorithm)'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MockMeetsData.allAvailableInterests.map((interest) {
                      final isSelected = _selectedInterests.contains(interest);
                      return FilterChip(
                        selected: isSelected,
                        label: Text('#$interest'),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.normal,
                          color: isSelected ? Colors.white : CoopleTheme.textMuted,
                        ),
                        selectedColor: CoopleTheme.pink,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected
                                ? CoopleTheme.pink
                                : Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedInterests.add(interest);
                            } else {
                              if (_selectedInterests.length > 1) {
                                _selectedInterests.remove(interest);
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // SUBMIT BUTTON
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [CoopleTheme.pink, CoopleTheme.purple],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: CoopleTheme.pink.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                if (_titleController.text.trim().isEmpty) return;

                int capacity = 1;
                if (_selectedFormat == MeetFormat.twoMaleTwoFemale) {
                  capacity = 2;
                } else if (_selectedFormat == MeetFormat.equalGroup) {
                  capacity = _equalGroupCapacityPerGender;
                }

                widget.viewModel.createNewMeet(
                  title: _titleController.text.trim(),
                  purpose: _purposeController.text.trim(),
                  category: _selectedCategory,
                  spotName: _spotNameController.text.trim(),
                  spotAddress: _spotAddressController.text.trim(),
                  distanceKm: 1.8,
                  scheduledTime: _timeController.text.trim(),
                  format: _selectedFormat,
                  equalCapacityPerGender: capacity,
                  requiredInterests: _selectedInterests.toList(),
                  perkBadge: '15% Off at Partner Spot',
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: CoopleTheme.bgCard,
                    content: Text(
                      '🎉 "${_titleController.text}" published to live feed!',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
              child: Text(
                '🚀 Publish & Broadcast Meet',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFF1F5F9),
      ),
    );
  }

  Widget _buildFormatOption({
    required MeetFormat format,
    required String title,
    required String subtitle,
    required String icon,
  }) {
    final isSelected = _selectedFormat == format;

    return InkWell(
      onTap: () => setState(() => _selectedFormat = format),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? CoopleTheme.pink.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? CoopleTheme.pink
                : Colors.white.withValues(alpha: 0.08),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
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
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: CoopleTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? CoopleTheme.pink : Colors.white38,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: CoopleTheme.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 13,
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: CoopleTheme.pink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
