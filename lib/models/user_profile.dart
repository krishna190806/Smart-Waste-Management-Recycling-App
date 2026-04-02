/// Simple user profile model
class UserProfile {
  final String name;
  final String email;
  int totalPoints;

  UserProfile({
    required this.name,
    required this.email,
    this.totalPoints = 0,
  });
}
