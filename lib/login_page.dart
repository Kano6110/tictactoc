import 'package:flutter/material.dart';
import 'api_service.dart';
import'oppage.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage>{
final usernameController=TextEditingController();
final passwordController=TextEditingController();
bool isLoading=false;

void login()async{
  setState(() {
    isLoading=true;
  });
  final res=await ApiService.post('login.php',{
    'username':usernameController.text,
    'password':passwordController.text,
  });
  setState(() {
    isLoading=false;
  });
  if(res['status']=='success'){
    int userId=res['user']['id'];
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:(context)=>OpPage(userId:userId),
      ),
    );
  }else{
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content:Text('Login Failed'))
    );
  }
}


@override
Widget build(BuildContext context){
  return Scaffold(
    appBar: AppBar(
      title:Text("Login Page"),
      centerTitle:true,
    ),
    body:Padding(padding: const EdgeInsets.all(16.0),
    child:Column(
      children: [
       TextField(
            controller:usernameController,
            decoration:InputDecoration(labelText:'Username'),
          ),
          TextField(
            controller:passwordController,
            decoration:InputDecoration(labelText:'Password'),
            obscureText:true,
          ),
          SizedBox(height:20),
          isLoading
          ? CircularProgressIndicator():ElevatedButton(onPressed: login, child: Text('Login')),
          SizedBox(height:10),
          TextButton(onPressed: (){
            Navigator.pushNamed(context, '/register');
          }, child: Text(" Register Here"))
      ],
    )
  )
  );
}
}