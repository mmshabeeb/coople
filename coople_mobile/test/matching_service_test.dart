import 'package:flutter_test/flutter_test.dart';
import 'package:coople_mobile/domain/models/user_profile.dart';
import 'package:coople_mobile/domain/models/meet_model.dart';
import 'package:coople_mobile/data/services/matching_service.dart';

void main() {
  group('MatchingService Tests', () {
    final testUser = UserProfile(
      id: 'usr_test_01',
      name: 'Maya Sen',
      age: 26,
      gender: Gender.female,
      occupation: 'UX Designer',
      bio: 'Loves specialty coffee and beach walks',
      neighborhood: 'Beach Road, Calicut',
      city: 'Kozhikode',
      interests: ['Specialty Coffee', 'Morning Walks', 'Art & Design'],
      preferredFormats: ['1 on 1 Meet'],
      avatarUrl: 'assets/images/coople_logo.png',
    );

    test('high matching score when interests and location align', () {
      const highMatchMeet = Meet(
        id: 'meet_test_01',
        title: 'Coffee @ HugaMug',
        purpose: 'Talk coffee and design',
        category: 'Coffee & Chill',
        spotName: 'HugaMug Cafe',
        spotAddress: 'PT Usha Road, Calicut',
        distanceKm: 1.2,
        scheduledTime: 'Today 5:30 PM',
        format: MeetFormat.oneOnOne,
        maleCapacity: 1,
        femaleCapacity: 1,
        attendees: [
          MeetAttendee(
            userId: 'usr_leo_01',
            name: 'Leo Varma',
            gender: Gender.male,
            avatarUrl: 'assets/images/coople_logo.png',
            isHost: true,
          ),
        ],
        requiredInterests: ['Specialty Coffee', 'Art & Design'],
        perkBadge: '15% off',
        host: MeetAttendee(
          userId: 'usr_leo_01',
          name: 'Leo Varma',
          gender: Gender.male,
          avatarUrl: 'assets/images/coople_logo.png',
          isHost: true,
        ),
      );

      final result = MatchingService.calculateMatch(
        user: testUser,
        meet: highMatchMeet,
      );

      expect(result.isEligible, isTrue);
      expect(result.scorePct, greaterThanOrEqualTo(85.0));
      expect(result.sharedInterests.contains('Specialty Coffee'), isTrue);
      expect(result.sharedInterests.contains('Art & Design'), isTrue);
    });

    test('ineligible when gender quota is full', () {
      const fullFemaleMeet = Meet(
        id: 'meet_test_02',
        title: 'Double Date Quad',
        purpose: 'Quad meet',
        category: 'Coffee & Chill',
        spotName: 'HugaMug Cafe',
        spotAddress: 'PT Usha Road, Calicut',
        distanceKm: 1.2,
        scheduledTime: 'Tonight',
        format: MeetFormat.twoMaleTwoFemale,
        maleCapacity: 2,
        femaleCapacity: 2,
        attendees: [
          MeetAttendee(
            userId: 'f1',
            name: 'Female 1',
            gender: Gender.female,
            avatarUrl: '',
          ),
          MeetAttendee(
            userId: 'f2',
            name: 'Female 2',
            gender: Gender.female,
            avatarUrl: '',
          ),
        ],
        requiredInterests: ['Specialty Coffee'],
        perkBadge: '',
        host: MeetAttendee(
          userId: 'f1',
          name: 'Female 1',
          gender: Gender.female,
          avatarUrl: '',
        ),
      );

      final result = MatchingService.calculateMatch(
        user: testUser,
        meet: fullFemaleMeet,
      );

      expect(result.isEligible, isFalse);
      expect(result.scorePct, lessThanOrEqualTo(50.0));
    });
  });
}
