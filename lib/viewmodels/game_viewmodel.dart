import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_core.dart';
import '../models/game_state.dart';
import '../models/game_stats.dart';

class GameViewModel extends ChangeNotifier {
  GameState _gameState = GameState.newGame(start: Player.x);
  AiDifficulty _difficulty = AiDifficulty.easy;
  Player _humanPlayer = Player.x;
  GameStats _stats = GameStats(); // track result
  int _aiTurnIndex = 0;
  final Random _random = Random();

  static const List<List<int>> _winningLines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // columns
    [0, 4, 8], [2, 4, 6], // diagonals
  ];

  GameState get gameState => _gameState;
  AiDifficulty get difficulty => _difficulty;
  GameStats get stats => _stats;
  Player get humanPlayer => _humanPlayer;
  Player get aiPlayer => _humanPlayer == Player.x ? Player.o : Player.x;

  //load saved stattistics
  GameViewModel() {
    _loadStats();
  }

  void _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wins = prefs.getInt('wins') ?? 0;
      final losses = prefs.getInt('losses') ?? 0;
      final draws = prefs.getInt('draws') ?? 0;
      _stats = GameStats(wins: wins, losses: losses, draws: draws);
      notifyListeners();
    } catch (e) {
      _stats = GameStats();
    }
  }

  //save statisctics to presistant storage
  Future<void> _saveStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('wins', _stats.wins);
      await prefs.setInt('losses', _stats.losses);
      await prefs.setInt('draws', _stats.draws);
    } catch (e) {
      //ingore errors
    }
  }

  //chnage Ai difficulty
  void setDifficulty(AiDifficulty diff) {
    _difficulty = diff;
    notifyListeners();
  }

  //player is X or O
  void setHumanPlayer(Player player) {
    _humanPlayer = player;
    notifyListeners();
  }

  //new game
  void resetGame() {
    _gameState = GameState.newGame(start: Player.x);
    _aiTurnIndex = 0;
    notifyListeners();

    if (_humanPlayer == Player.o) {
      _performAiMove();
    }
  }

  //player move
  void makeMove(int index) {
    if (_gameState.isComplete) return;
    if (!_isValidMove(_gameState.board, index)) return;
    if (_gameState.currentPlayer != _humanPlayer) return;

    _gameState = _applyMove(_gameState, index);

    if (_gameState.isComplete) {
      _updateStats();
      notifyListeners();
      return;
    }

    _performAiMove();
    notifyListeners();
  }

  void _performAiMove() {
    if (_gameState.isComplete) return;

    //add little bit delay for ai response
    Future.delayed(const Duration(milliseconds: 800), () {
      if (_gameState.isComplete) return;

      final aiMove = _getAIMove(
        _gameState.board,
        aiPlayer,
        _difficulty,
        _aiTurnIndex,
      );
      _aiTurnIndex++;

      if (aiMove != -1) {
        _gameState = _applyMove(_gameState, aiMove);
        if (_gameState.isComplete) {
          _updateStats();
        }
        notifyListeners();
      }
    });
  }

  //AI move accoding to difficulty level
  int _getAIMove(
    List<String?> board,
    Player aiPlayer,
    AiDifficulty difficulty,
    int aiTurnIndex,
  ) {
    switch (difficulty) {
      case AiDifficulty.easy:
        return _getRandomMove(board);
      case AiDifficulty.medium:
        return _getMediumMove(board, aiPlayer, aiTurnIndex);
      case AiDifficulty.hard:
        return _getHardMove(board, aiPlayer);
    }
  }

  // easy mode (randome moves)
  int _getRandomMove(List<String?> board) {
    final legal = _getLegalMoves(board);
    if (legal.isEmpty) return -1;
    return legal[_random.nextInt(legal.length)];
  }

  // medium mode (random move + hard moves)
  int _getMediumMove(List<String?> board, Player aiPlayer, int aiTurnIndex) {
    if (aiTurnIndex % 2 == 0) {
      return _getRandomMove(board);
    }
    return _getHardMove(board, aiPlayer);
  }

  // hard mode (hard move accdoing to pesudo code 1)
  int _getHardMove(List<String?> board, Player aiPlayer) {
    final aiMark = playerToMark(aiPlayer);
    final oppMark = playerToMark(_nextPlayer(aiPlayer));

    //1. If you or your opponent has two in a row (row, column, or diagonal), play in the remaining square
    final winPos = _findWinningMove(board, aiMark);
    if (winPos >= 0) return winPos;

    final block = _findWinningMove(board, oppMark);
    if (block >= 0) return block;

    //2. Otherwise, if there's a move that creates two lines of two in a row, play that move
    final fork = _findForkMove(board, aiMark);
    if (fork >= 0) return fork;

    //3. Otherwise, if the center is free, play there
    if (board[4] == null) return 4;

    //4. Otherwise, if your opponent has played in a corner, play the opposite corner
    final corners = [0, 2, 6, 8];
    final opposite = {0: 8, 2: 6, 6: 2, 8: 0};
    for (final corner in corners) {
      if (board[corner] == oppMark) {
        final oppCorner = opposite[corner]!;
        if (board[oppCorner] == null) return oppCorner;
      }
    }

    //5. Otherwise, if there's a free corner, play there
    for (final corner in corners) {
      if (board[corner] == null) return corner;
    }

    //6. Otherwise, play on any empty square
    final legal = _getLegalMoves(board);
    return legal.isNotEmpty ? legal.first : -1;
  }

  // helper funtions

  Player _nextPlayer(Player p) => p == Player.x ? Player.o : Player.x;
  //check validity of move
  bool _isValidMove(List<String?> board, int pos) {
    if (pos < 0 || pos >= 9) return false;
    return board[pos] == null;
  }

  List<int> _getLegalMoves(List<String?> board) {
    final moves = <int>[];
    for (int i = 0; i < 9; i++) {
      if (board[i] == null) moves.add(i);
    }
    return moves;
  }

  //check winner
  String? _checkWinner(List<String?> board) {
    for (final line in _winningLines) {
      final a = board[line[0]];
      final b = board[line[1]];
      final c = board[line[2]];
      if (a != null && a == b && b == c) {
        return a;
      }
    }
    return null;
  }

  // check game is draw
  bool _isDraw(List<String?> board) {
    if (_checkWinner(board) != null) return false;
    return board.where((c) => c == null).isEmpty;
  }

  //find, is there any winning moves
  int _findWinningMove(List<String?> board, String mark) {
    for (final line in _winningLines) {
      int nullCount = 0;
      int markCount = 0;
      int nullPos = -1;

      for (final pos in line) {
        if (board[pos] == null) {
          nullCount++;
          nullPos = pos;
        } else if (board[pos] == mark) {
          markCount++;
        }
      }

      if (markCount == 2 && nullCount == 1) {
        return nullPos;
      }
    }
    return -1;
  }

  // finding fork move
  int _findForkMove(List<String?> board, String mark) {
    final legal = _getLegalMoves(board);

    for (final pos in legal) {
      final testBoard = List<String?>.from(board);
      testBoard[pos] = mark;

      int winningMoves = 0;
      for (int i = 0; i < 9; i++) {
        if (testBoard[i] == null) {
          final testBoard2 = List<String?>.from(testBoard);
          testBoard2[i] = mark;
          if (_checkWinner(testBoard2) == mark) {
            winningMoves++;
          }
        }
      }

      if (winningMoves >= 2) {
        return pos;
      }
    }
    return -1;
  }

  //apply moves to the game state
  GameState _applyMove(GameState state, int pos) {
    if (state.isComplete) return state;
    if (!_isValidMove(state.board, pos)) return state;

    final mark = playerToMark(state.currentPlayer);
    final newBoard = List<String?>.from(state.board);
    newBoard[pos] = mark;
    final newMoveLog = List<Move>.from(state.moveLog)
      ..add(Move(pos, state.currentPlayer));

    final winnerMark = _checkWinner(newBoard);
    if (winnerMark != null) {
      return state.copyWith(
        board: newBoard,
        moveLog: newMoveLog,
        isComplete: true,
        winner: winnerMark,
      );
    }

    if (_isDraw(newBoard)) {
      return state.copyWith(
        board: newBoard,
        moveLog: newMoveLog,
        isComplete: true,
        winner: 'draw',
      );
    }

    final next = _nextPlayer(state.currentPlayer);
    return state.copyWith(
      board: newBoard,
      moveLog: newMoveLog,
      currentPlayer: next,
    );
  }

  //undo moves from game sate
  GameState _undo(GameState state, {int steps = 1}) {
    if (state.moveLog.isEmpty || steps <= 0) return state;

    final newMoveLog = List<Move>.from(state.moveLog);
    final newBoard = List<String?>.from(state.board);
    var removed = 0;

    while (removed < steps && newMoveLog.isNotEmpty) {
      final last = newMoveLog.removeLast();
      newBoard[last.pos] = null;
      removed++;
    }

    final newCurrent = newMoveLog.isNotEmpty
        ? _nextPlayer(newMoveLog.last.player)
        : state.startPlayer;

    return state.copyWith(
      board: newBoard,
      moveLog: newMoveLog,
      isComplete: false,
      winner: null,
      currentPlayer: newCurrent,
    );
  }

  //update statistics
  void _updateStats() async {
    final humanMark = playerToMark(_humanPlayer);
    final aiMark = playerToMark(aiPlayer);

    if (_gameState.winner == humanMark) {
      _stats.addWin();
    } else if (_gameState.winner == aiMark) {
      _stats.addLoss();
    } else if (_gameState.winner == 'draw') {
      _stats.addDraw();
    }

    await _saveStats();
    notifyListeners();
  }

  //undo move
  void undoMove() {
    if (_gameState.moveLog.isEmpty) return;

    _gameState = _undo(_gameState, steps: 2);
    _gameState = _gameState.copyWith(currentPlayer: _humanPlayer);

    if (_aiTurnIndex > 0) _aiTurnIndex--;
    notifyListeners();
  }

  //check winner and validmove methods are private , but for unit testings these methods are needed
  String? testWinner(List<String?> board) {
    return _checkWinner(board);
  }

  bool testValidMove(List<String?> board, int pos) {
    return _isValidMove(board, pos);
  }
}
