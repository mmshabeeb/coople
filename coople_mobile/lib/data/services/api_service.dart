import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:coople_mobile/domain/models/meet_model.dart';
import 'package:coople_mobile/domain/models/user_profile.dart';
import 'package:coople_mobile/data/services/mock_meets_data.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000/api/v1';

  /// Fetch all meets from the SQLite REST API with fallback to mock data
  static Future<List<Meet>> getMeets() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/meets'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] is List) {
          final List list = data['data'];
          final List<Meet> parsed = [];

          for (final item in list) {
            try {
              MeetFormat fmt = MeetFormat.oneOnOne;
              final rawFmt = item['format'] as String?;
              if (rawFmt == 'twoMaleTwoFemale') {
                fmt = MeetFormat.twoMaleTwoFemale;
              } else if (rawFmt == 'equalGroup') {
                fmt = MeetFormat.equalGroup;
              }

              final attendeesJson = item['attendees'] as List? ?? [];
              final List<MeetAttendee> attendees = attendeesJson.map((a) {
                return MeetAttendee(
                  userId: a['userId'] ?? 'usr-0',
                  name: a['name'] ?? 'Attendee',
                  gender: (a['gender'] == 'female')
                      ? Gender.female
                      : Gender.male,
                  avatarUrl: a['avatarUrl'] ??
                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
                  isHost: a['isHost'] == true,
                  age: (a['age'] is int) ? a['age'] : 25,
                );
              }).toList();

              final hostJson = item['host'] ?? {};
              final host = MeetAttendee(
                userId: hostJson['userId'] ?? 'usr-host',
                name: hostJson['name'] ?? 'Host',
                gender: (hostJson['gender'] == 'female')
                    ? Gender.female
                    : Gender.male,
                avatarUrl: hostJson['avatarUrl'] ??
                    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
                isHost: true,
                age: (hostJson['age'] is int) ? hostJson['age'] : 26,
              );

              parsed.add(Meet(
                id: item['id'] ?? 'meet_${DateTime.now().millisecondsSinceEpoch}',
                title: item['title'] ?? 'Meet',
                purpose: item['purpose'] ?? 'Social meetup',
                category: item['category'] ?? 'Coffee',
                spotName: item['spotName'] ?? 'Calicut Spot',
                spotAddress: item['spotAddress'] ?? 'Calicut, Kerala',
                distanceKm: (item['distanceKm'] is num)
                    ? (item['distanceKm'] as num).toDouble()
                    : 1.2,
                scheduledTime: item['scheduledTime'] ?? '7:30 PM',
                format: fmt,
                maleCapacity: (item['maleCapacity'] is int)
                    ? item['maleCapacity']
                    : 1,
                femaleCapacity: (item['femaleCapacity'] is int)
                    ? item['femaleCapacity']
                    : 1,
                attendees: attendees,
                requiredInterests: (item['requiredInterests'] is List)
                    ? List<String>.from(item['requiredInterests'])
                    : ['Coffee', 'Vibes'],
                perkBadge: item['perkBadge'] ?? 'Spot Verified',
                host: host,
                matchScore: 90.0,
              ));
            } catch (e) {
              debugPrint('[ApiService] Error parsing meet item: $e');
            }
          }

          if (parsed.isNotEmpty) {
            debugPrint('[ApiService] Successfully loaded ${parsed.length} meets from SQLite backend');
            return parsed;
          }
        }
      }
    } catch (e) {
      debugPrint('[ApiService] Backend unreachable ($e). Falling back to mock data.');
    }

    return MockMeetsData.getInitialMeets();
  }

  /// Create a new Meet and persist to SQLite backend
  static Future<bool> createMeet({
    required String title,
    required String purpose,
    required String category,
    required String spotName,
    required String spotAddress,
    required String formatKey,
    required int maxAttendees,
    required String creatorId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/meets'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'title': title,
              'category': category,
              'format': formatKey,
              'spotName': spotName,
              'notes': purpose,
              'maxAttendees': maxAttendees,
              'creatorId': creatorId,
            }),
          )
          .timeout(const Duration(seconds: 4));

      return response.statusCode == 201;
    } catch (e) {
      debugPrint('[ApiService] Failed to persist meet to backend: $e');
      return false;
    }
  }

  /// Record BLE Handshake proximity check with backend
  static Future<Map<String, dynamic>?> verifyHandshake({
    required String meetId,
    required String user1Id,
    required String user2Id,
    required int rssiDbm,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/proximity/handshake'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'meetId': meetId,
              'user1Id': user1Id,
              'user2Id': user2Id,
              'rssiDbm': rssiDbm,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('[ApiService] Handshake call error: $e');
    }
    return null;
  }
}
