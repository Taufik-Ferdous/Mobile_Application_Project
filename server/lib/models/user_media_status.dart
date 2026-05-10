class UserMediaStatus {
  final int? id;
  final int userId;
  final int mediaId;
  final String status; // watchlist, wishlist, watched, skipped

  UserMediaStatus({
    this.id,
    required this.userId,
    required this.mediaId,
    required this.status,
  });

  factory UserMediaStatus.fromMap(Map<String, dynamic> map) {
    return UserMediaStatus(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      mediaId: map['media_id'] as int,
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'media_id': mediaId,
      'status': status,
    };
  }
}
