// // ignore: file_names
// import 'package:flutter/material.dart';
// import 'game_page.dart';
// class OpPage extends StatelessWidget {
//   const OpPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Tic Tac Toe'),
//       ),
//       body:Center(
//         child: Column(
//           children: [
//             SizedBox(height: 20,),
//             ElevatedButton(onPressed:(){
//               Navigator.of(context).push(
//                 MaterialPageRoute(builder: (context)=>GamePage(isBot:false))
//               );
//             }, child: Text("player vs palyer")),
//             SizedBox(height: 20,),
//             ElevatedButton(onPressed: (){
//               Navigator.of(context).push(
//                   MaterialPageRoute(builder: (context)=>GamePage(isBot:true))
//               );
//             }, child: Text("player vs Bot"))
//           ],
//         ),
//       )
//     );
//   }
// }
// ignore: file_names
import 'package:flutter/material.dart';
import 'game_page.dart';
import 'api_service.dart';
import 'MultiplayerGamePage.dart';

class OpPage extends StatelessWidget {
  final int userId;

  const OpPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
       print("OpPage userId: $userId");
    return Scaffold(
      appBar: AppBar(
        title: Text('Tic Tac Toe'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GamePage(
                      isBot: false,
                      userId: userId,
                      matchId: 0,
                    ),
                  ),
                );
              },
              child: Text("Player vs Player"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GamePage(
                      isBot: true,
                      userId: userId,
                      matchId: 0,
                    ),
                  ),
                );
              },
              child: Text("Player vs Bot"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await startMultiplayerGame(userId, context);
              },
              child: Text("Multiplayer"),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> startMultiplayerGame(int userId, BuildContext context) async {
  final joinRes = await ApiService.post('join_match.php', {
  'user_id': userId,
});
print("Raw response from join_match.php: $joinRes");
if (joinRes['status'] == 'success') {
  // User joined an existing match
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MultiplayerGamePage(
        userId: userId,
        matchId: joinRes['match_id'],
        role: joinRes['role'], // "X" or "O"
      ),
    ),
  );
} else {
  // No match to join → create a new match
  final createRes = await ApiService.post('create_match.php', {
    'user_id': userId,
  });
  print("Raw response from create_match.php: $createRes");

  if (createRes['status'] == 'success') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiplayerGamePage(
          userId: userId,
          matchId: createRes['match_id'],
          role: createRes['role'], // always "X" for creator
        ),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to start multiplayer game')),
    );
  }
}

}