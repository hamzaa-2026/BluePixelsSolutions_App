class UserProfile {
  final int id;
  final String username;
  final String email;
  final String phoneNumber;
  final String profilePicture;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.profilePicture,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      username: '${json['username'] ?? ''}',
      email: '${json['email'] ?? ''}',
      phoneNumber: '${json['phoneNumber'] ?? ''}',
      profilePicture: '${json['profilePicture'] ?? ''}',
    );
  }
}

