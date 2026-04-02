// AppUser model — pure Dart, no Firebase imports
class AppUser {
  final String uid;
  final String name;
  final int points;

  const AppUser({
    required this.uid,
    required this.name,
    this.points = 0,
  });
}
