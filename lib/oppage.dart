// ignore: file_names
import 'package:flutter/material.dart';
import 'game_page.dart';
class OpPage extends StatelessWidget {
  const OpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tic Tac Toe'),
      ),
      body:Center(
        child: Column(
          children: [
            SizedBox(height: 20,),
            ElevatedButton(onPressed:(){
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context)=>GamePage(isBot:false))
              );
            }, child: Text("player vs palyer")),
            SizedBox(height: 20,),
            ElevatedButton(onPressed: (){
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (context)=>GamePage(isBot:true))
              );
            }, child: Text("player vs Bot"))
          ],
        ),
      )
    );
  }
}