//tracking game statistics
class GameStats {
  int wins;
  int losses;
  int draws;

  GameStats({this.wins = 0, this.losses = 0, this.draws = 0});

  // Create GameStats
  factory GameStats.fromJson(Map<String, dynamic> json) {
    return GameStats(
      wins: json['wins'] ?? 0,
      losses: json['losses'] ?? 0,
      draws: json['draws'] ?? 0,
    );
  }

  // Convert GameStats
  Map<String, dynamic> toJson() {
    return {'wins': wins, 'losses': losses, 'draws': draws};
  }

  // add to win counter
  void addWin() {
    wins++;
  }

  // add to loss counter
  void addLoss() {
    losses++;
  }

  // add to draw
  void addDraw() {
    draws++;
  }

  // total games played
  int get totalGames => wins + losses + draws;

  GameStats copyWith({int? wins, int? losses, int? draws}) {
    return GameStats(
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      draws: draws ?? this.draws,
    );
  }
}
