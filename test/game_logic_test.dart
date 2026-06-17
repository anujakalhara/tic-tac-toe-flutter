import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_game/models/game_core.dart';
import 'package:tic_tac_toe_game/viewmodels/game_viewmodel.dart';

void main() {
  group('Game Logic Tests', () {
    late GameViewModel gameViewModel;

    setUp(() {
      gameViewModel = GameViewModel();
    });

    //winning condions
    group('Winning Conditiona', () {
      test('should detect row wins', () {
        //row win on top row
        final board = ['X', 'X', 'X', 'O', 'O', null, null, null, null];
        expect(gameViewModel.testWinner(board), equals('X'));
      });

      test('should detect column wins', () {
        //column win in left colum
        final board = ['X', 'O', null, 'X', 'O', null, 'X', null, null];
        expect(gameViewModel.testWinner(board), equals('X'));
      });

      test('should detect diagonal wins', () {
        //diagnoal wins
        final board = ['X', 'O', null, 'O', 'X', null, null, null, 'X'];
        expect(gameViewModel.testWinner(board), equals('X'));
      });

      test('should detect draw state', () {
        //game draw
        final drawBoard = ['X', 'O', 'X', 'O', 'O', 'X', 'O', 'X', 'O'];
        expect(gameViewModel.testWinner(drawBoard), isNull);
      });
    });

    // valid move check
    group('Valid Move Checking', () {
      test('should accept moves on empty squares', () {
        final emptyBoard = List<String?>.filled(9, null);

        for (int i = 0; i < 9; i++) {
          expect(gameViewModel.testValidMove(emptyBoard, i), isTrue);
        }
        final partialBoard = [
          'X',
          null,
          'O',
          null,
          null,
          null,
          null,
          null,
          null,
        ];
        expect(
          gameViewModel.testValidMove(
            partialBoard,
            1,
          ), //valid move in empty postion
          isTrue,
        );
      });

      test('should reject moves on occupied squares', () {
        //test with occupied squres
        final board = ['X', 'O', null, 'X', null, 'O', null, null, null];

        expect(gameViewModel.testValidMove(board, 0), isFalse);
        expect(gameViewModel.testValidMove(board, 1), isFalse);

        //empty postions will be valid
        expect(gameViewModel.testValidMove(board, 2), isTrue);
      });
    });

    //game state tracking
    group('Game State Tracking', () {
      test('should create new game ', () {
        gameViewModel.resetGame();
        final gameState = gameViewModel.gameState;

        expect(gameState.board.every((cell) => cell == null), isTrue);
        expect(gameState.currentPlayer, equals(Player.x));
        expect(gameState.isComplete, isFalse);
        expect(gameState.winner, isNull);
        expect(gameState.moveLog.isEmpty, isTrue);
      });

      test('should track moves in move log', () {
        gameViewModel.resetGame();

        gameViewModel.makeMove(4);

        final gameState = gameViewModel.gameState;
        expect(gameState.moveLog.length, greaterThan(0));

        //find position 4 , x move in move log
        final ourMove = gameState.moveLog.any(
          (move) => move.pos == 4 && move.player == Player.x,
        );
        expect(ourMove, isTrue);
      });

      test('should handle player switching', () {
        gameViewModel.resetGame();

        //player as x defult
        expect(gameViewModel.humanPlayer, equals(Player.x));
        expect(gameViewModel.aiPlayer, equals(Player.o));

        //player as O
        gameViewModel.setHumanPlayer(Player.o);
        expect(gameViewModel.humanPlayer, equals(Player.o));
        expect(gameViewModel.aiPlayer, equals(Player.x));
      });

      test('should track game stats when game complete', () async {
        gameViewModel.resetGame();

        final availableMoves = [0, 1, 2, 3, 4, 5, 6, 7, 8];
        availableMoves.shuffle();

        for (int move in availableMoves) {
          if (!gameViewModel.gameState.isComplete) {
            gameViewModel.makeMove(move);

            await Future.delayed(
              Duration(milliseconds: 1000),
            ); //delay because ai has little delay to response
          }
        }

        expect(gameViewModel.gameState.isComplete, isTrue);

        expect(
          gameViewModel.stats.wins >= 1 ||
              gameViewModel.stats.losses >= 1 ||
              gameViewModel.stats.draws >= 1,
          isTrue, // atleast one win/loss/draw
        );
      });
    });

    //diffulty mode chnage
    group('AI Behavior', () {
      test('should change AI difficulty', () {
        gameViewModel.setDifficulty(AiDifficulty.easy);
        expect(gameViewModel.difficulty, equals(AiDifficulty.easy));

        gameViewModel.setDifficulty(AiDifficulty.hard);
        expect(gameViewModel.difficulty, equals(AiDifficulty.hard));
      });
    });

    //undo move
    group('Undo Move', () {
      test('should undo last move', () {
        gameViewModel.resetGame();

        //make move
        gameViewModel.makeMove(4);
        expect(gameViewModel.gameState.board[4], equals('X'));

        //undo the move
        gameViewModel.undoMove();
        expect(gameViewModel.gameState.board[4], isNull);
      });
    });
  });
}
