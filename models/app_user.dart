class AppUser {
  final String uid;
  final String? username;
  final String? phone;
  final String? avatarUrl;
  final int points;
  final List<String> solvedEquations;
  final List<String> solvedTasks;
  final bool isAdmin;

  AppUser({
    required this.uid,
    this.username,
    this.phone,
    this.avatarUrl,
    this.points = 0,
    this.solvedEquations = const [],
    this.solvedTasks = const [],
    this.isAdmin = false,
  });
}