import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/repo.dart';

class UserPhotoItem {
  const UserPhotoItem({
    required this.id,
    required this.storagePath,
    required this.position,
    required this.selfieMatched,
  });

  final String id;
  final String storagePath;
  final int position;
  final bool selfieMatched;

  factory UserPhotoItem.fromMap(Map<String, dynamic> m) => UserPhotoItem(
        id: m['id'] as String,
        storagePath: m['storage_path'] as String,
        position: m['position'] as int,
        selfieMatched: m['selfie_matched'] as bool? ?? false,
      );
}

class DepositOrder {
  const DepositOrder({
    required this.orderId,
    required this.amountInr,
    required this.keyId,
  });

  final String orderId;
  final int amountInr;
  final String keyId;
}

abstract class TrustRepository {
  Future<List<UserPhotoItem>> myPhotos();
  Future<void> uploadPhoto({required Uint8List bytes, required int position});
  Future<String?> signedPhotoUrl({
    required String targetUserId,
    required String storagePath,
  });
  Future<bool> isVerified();
  Future<String?> latestKycStatus();
  Future<String> submitSelfie(Uint8List bytes);
  Future<String> submitSelfieVideo({
    required Uint8List videoBytes,
    Uint8List? thumbnailBytes,
    required List<String> challenges,
  });
  Future<String> startKycSession({String? vendorRef});
  Future<DepositOrder> createDepositOrder(String seatId);
}

class RepoTrustRepository implements TrustRepository {
  RepoTrustRepository(this._repo);

  final CoopleRepo _repo;

  @override
  Future<List<UserPhotoItem>> myPhotos() async {
    final uid = _repo.uid;
    if (uid == null) return const [];
    final rows = await _repo.db
        .from('photos')
        .select('id,storage_path,position,selfie_matched')
        .eq('user_id', uid)
        .order('position') as List;
    return rows
        .map((e) => UserPhotoItem.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> uploadPhoto({
    required Uint8List bytes,
    required int position,
  }) async {
    final uid = _repo.uid;
    if (uid == null) {
      throw const FormatException('Please sign in first.');
    }
    final path = '$uid/$position.jpg';
    await _repo.db.storage.from('photos').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    await _repo.db.rpc('register_photo', params: {
      'p_storage_path': path,
      'p_position': position,
    });
  }

  @override
  Future<String?> signedPhotoUrl({
    required String targetUserId,
    required String storagePath,
  }) async {
    final res = await _repo.db.functions.invoke(
      'photo-url',
      body: {
        'target_user_id': targetUserId,
        'storage_path': storagePath,
      },
    );
    final data = res.data as Map<String, dynamic>?;
    return data?['signed_url'] as String?;
  }

  @override
  Future<bool> isVerified() async {
    final profile = await _repo.myProfile();
    return profile?['verified_at'] != null;
  }

  @override
  Future<String?> latestKycStatus() async {
    final res = await _repo.db.rpc('my_latest_kyc_status');
    return res as String?;
  }

  @override
  Future<String> submitSelfie(Uint8List bytes) async {
    final uid = _repo.uid;
    if (uid == null) {
      throw const FormatException('Please sign in first.');
    }
    final path = '$uid/selfie.jpg';
    await _repo.db.storage.from('photos').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    final res = await _repo.db.rpc('submit_selfie_verification', params: {
      'p_storage_path': path,
    });
    return (res as String?) ?? 'pending';
  }

  @override
  Future<String> submitSelfieVideo({
    required Uint8List videoBytes,
    Uint8List? thumbnailBytes,
    required List<String> challenges,
  }) async {
    final uid = _repo.uid;
    if (uid == null) {
      throw const FormatException('Please sign in first.');
    }
    String? thumbPath;
    if (thumbnailBytes != null) {
      thumbPath = '$uid/selfie.jpg';
      await _repo.db.storage.from('photos').uploadBinary(
            thumbPath,
            thumbnailBytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
    }
    final videoPath = '$uid/selfie_verification.mp4';
    await _repo.db.storage.from('photos').uploadBinary(
          videoPath,
          videoBytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'video/mp4',
          ),
        );
    final res = await _repo.db.rpc('submit_selfie_verification', params: {
      'p_storage_path': thumbPath,
      'p_video_path': videoPath,
      'p_challenges': challenges,
    });
    return (res as String?) ?? 'pending';
  }

  @override
  Future<String> startKycSession({String? vendorRef}) async {
    final res = await _repo.db.functions.invoke(
      'kyc-verify',
      body: {'vendor_ref': ?vendorRef},
    );
    final data = res.data as Map<String, dynamic>? ?? const {};
    if (data['verified'] == true) return 'verified';
    return (data['status'] as String?) ?? 'pending';
  }

  @override
  Future<DepositOrder> createDepositOrder(String seatId) async {
    final res = await _repo.db.functions.invoke(
      'razorpay-deposit',
      body: {'seat_id': seatId},
    );
    final data = res.data as Map<String, dynamic>;
    return DepositOrder(
      orderId: data['order_id'] as String,
      amountInr: (data['amount_inr'] as num).toInt(),
      keyId: data['key_id'] as String,
    );
  }
}

class PreviewTrustRepository implements TrustRepository {
  final List<UserPhotoItem> _photos = [];
  bool _verified = false;

  @override
  Future<List<UserPhotoItem>> myPhotos() async => List.unmodifiable(_photos);

  @override
  Future<void> uploadPhoto({
    required Uint8List bytes,
    required int position,
  }) async {
    _photos.removeWhere((p) => p.position == position);
    _photos.add(
      UserPhotoItem(
        id: 'photo-$position',
        storagePath: 'preview/$position.jpg',
        position: position,
        selfieMatched: position == 1 && _verified,
      ),
    );
    _photos.sort((a, b) => a.position.compareTo(b.position));
  }

  @override
  Future<String?> signedPhotoUrl({
    required String targetUserId,
    required String storagePath,
  }) async =>
      null;

  @override
  Future<bool> isVerified() async => _verified;

  @override
  Future<String?> latestKycStatus() async => _verified ? 'verified' : null;

  @override
  Future<String> submitSelfie(Uint8List bytes) async {
    await uploadPhoto(bytes: bytes, position: 1);
    return 'pending';
  }

  @override
  Future<String> submitSelfieVideo({
    required Uint8List videoBytes,
    Uint8List? thumbnailBytes,
    required List<String> challenges,
  }) async {
    if (thumbnailBytes != null) {
      await uploadPhoto(bytes: thumbnailBytes, position: 1);
    }
    return 'pending';
  }

  @override
  Future<String> startKycSession({String? vendorRef}) async {
    _verified = true;
    return 'verified';
  }

  @override
  Future<DepositOrder> createDepositOrder(String seatId) async => DepositOrder(
        orderId: 'order_preview_$seatId',
        amountInr: 99,
        keyId: 'rzp_test_placeholder',
      );
}

final trustRepositoryProvider = Provider<TrustRepository>((ref) {
  final repo = ref.watch(repoProvider);
  if (repo == null) return PreviewTrustRepository();
  return RepoTrustRepository(repo);
});
