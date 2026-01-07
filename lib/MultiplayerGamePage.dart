import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';

class MultiplayerGamePage extends StatefulWidget {
  final int userId;
  final int matchId;
  final String role; 

  const MultiplayerGamePage({
    super.key,
    required this.userId,
    required this.matchId,
    required this.role,
  });

  @override
  State<MultiplayerGamePage> createState() => _MultiplayerGamePageState();
}

class _MultiplayerGamePageState extends State<MultiplayerGamePage> {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String winner = '';
  Timer? pollingTimer;

  @override
  void initState() {
    super.initState();
    currentPlayer = 'X';
    fetchMoves(); // fetch initial moves
    startPolling(); // start polling every second
  }

  @override
  void dispose() {
    pollingTimer?.cancel();
    super.dispose();
  }

  void startPolling() {
    pollingTimer = Timer.periodic(Duration(seconds: 1), (_) {
      fetchMoves();
    });
  }

  Future<void> fetchMoves() async {
    try {
      final res = await ApiService.get('get_moves.php?match_id=${widget.matchId}');
      if (res['status'] == 'finished') {
        setState(() {
          winner = res['winner'];
          board = parseMoves(res['moves']);
        });
        pollingTimer?.cancel();
        return;
      }

      if (res['moves'] != null && res['current_turn'] != null) {
        setState(() {
          board = parseMoves(res['moves']);
          currentPlayer = res['current_turn'];
        });
      }
    } catch (e) {
      print('Error fetching moves: $e');
    }
  }

  List<String> parseMoves(String movesStr) {
    List<String> newBoard = List.filled(9, '');
    if (movesStr.isEmpty) return newBoard;

    final moves = movesStr.split(';');
    for (var move in moves) {
      if (move.length < 2) continue;
      String player = move[0];
      int pos = int.parse(move.substring(1));
      newBoard[pos] = player;
    }
    return newBoard;
  }

  void handleTap(int index) async {
    if (board[index] != '' || winner != '' || currentPlayer != widget.role) return;

    try {
      final res = await ApiService.post('make_move.php', {
        'match_id': widget.matchId,
        'position': index,
      });

      if (res['status'] == 'success') {
        fetchMoves();
      } else if (res['status'] == 'finished') {
        setState(() {
          winner = res['winner'];
          board = parseMoves(res['moves']);
        });
        pollingTimer?.cancel();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Invalid move')),
        );
      }
    } catch (e) {
      print('Error making move: $e');
    }
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      winner = '';
      currentPlayer = 'X';
    });
    fetchMoves(); // refresh moves from server
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Multiplayer Tic Tac Toe"),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            winner == ''
                ? (currentPlayer == widget.role
                    ? "Your Turn ($currentPlayer)"
                    : "Opponent's Turn ($currentPlayer)")
                : (winner == 'Draw' ? "It's a Draw!" : "Winner: $winner"),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            itemCount: 9,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
            itemBuilder: (context, index) => GestureDetector(
              onTap: () => handleTap(index),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                ),
                child: Center(
                  child: Text(
                    board[index],
                    style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(onPressed: resetGame, child: Text("Refresh Board")),
        ],
      ),
    );
  }
}
