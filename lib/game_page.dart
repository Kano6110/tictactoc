import 'package:flutter/material.dart';


class GamePage extends StatefulWidget {
  final int userId;
  final bool isBot;
  final int matchId;
  const GamePage({super.key,required this.isBot,required this.userId,required this.matchId});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {

  List<String> board=List.filled(9, '');
  String currentPlayer="x";
  String winner="";
  String message="";

void handleTap(int index) {
  if (board[index] != '' || winner != '') return;

  setState(() {
    board[index] = currentPlayer;

    if (checkWinner(currentPlayer)) {
      winner = currentPlayer;
      return;
    }

    if (!board.contains('')) {
      winner = 'Draw';
      return;
    }

    if(widget.isBot){
      currentPlayer='o';
    } else{
      currentPlayer=currentPlayer=='x'?'o':'x';
    }

  });

  if (widget.isBot && winner == '') {
    Future.delayed(Duration(milliseconds: 200), () {
      botMove();
    });
  }
}


int minimax(List<String> newBoard, int depth, bool isMaximizing) {
  // Bot wins → +10
  if (checkWinner('O')) return 10 - depth;

  // Player wins → -10
  if (checkWinner('X')) return depth - 10;

  // No more moves → draw
  if (!newBoard.contains('')) return 0;

  // Maximizing (bot)
  if (isMaximizing) {
    int bestScore = -999;

    for (int i = 0; i < 9; i++) {
      if (newBoard[i] == '') {
        newBoard[i] = 'O';
        int score = minimax(newBoard, depth + 1, false);
        newBoard[i] = '';
        bestScore = score > bestScore ? score : bestScore;
      }
    }

    return bestScore;
  }

  // Minimizing (human)
  else {
    int bestScore = 999;

    for (int i = 0; i < 9; i++) {
      if (newBoard[i] == '') {
        newBoard[i] = 'X';
        int score = minimax(newBoard, depth + 1, true);
        newBoard[i] = '';
        bestScore = score < bestScore ? score : bestScore;
      }
    }

    return bestScore;
  }
}


void botMove() {
  int bestScore = -999;
  int bestMove = -1;

  for (int i = 0; i < 9; i++) {
    if (board[i] == '') {
      board[i] = 'O'; // bot move
      int score = minimax(board, 0, false);
      board[i] = ''; // undo move

      if (score > bestScore) {
        bestScore = score;
        bestMove = i;
      }
    }
  }

  setState(() {
    board[bestMove] = 'O';

    if (checkWinner('O')) {
      winner = 'O';
    } else if (!board.contains('')) {
      winner = 'Draw';
    } else {
      currentPlayer = 'X';
    }
  });
}


   bool checkWinner(String player) {
    List<List<int>> winPatterns = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var pattern in winPatterns) {
      if (board[pattern[0]] == player &&
          board[pattern[1]] == player &&
          board[pattern[2]] == player) {
        return true;
      }
    }
    return false;
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      winner = '';
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("Tic Tac Toc"),
      ),
      body:Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            winner==''
            ?'Turn:$currentPlayer':(winner=='Draw'?"its a Draw!!":"Winner:$winner"),
            style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20,),
          GridView.builder(
           shrinkWrap: true,
           itemCount: 9,
           gridDelegate: 
           SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3),
            itemBuilder: (context,index)=>GestureDetector(
              onTap:()=>handleTap(index),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                ),
                child: Center(
                  child: Text(
                    board[index],
                    style: TextStyle(fontSize:50,fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
           ),
           SizedBox(height: 20,),
           ElevatedButton(onPressed: resetGame, child: Text("Resyart")),

        ],
      
      ),
      

    );
  }
}