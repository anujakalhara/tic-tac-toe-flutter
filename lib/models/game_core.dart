enum Player { x, o }

/// ai difficltuy levls
enum AiDifficulty { easy, medium, hard }

/// Convert player enum to string for display
String playerToMark(Player p) => p == Player.x ? 'X' : 'O';

/// move in game
class Move {
  final int pos;
  final Player player;

  Move(this.pos, this.player);
}
