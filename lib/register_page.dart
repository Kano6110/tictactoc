import 'package:flutter/material.dart';
import 'api_service.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();

}
class _RegisterPageState extends State<RegisterPage>{
  final usernameController=TextEditingController();
  final passwordController=TextEditingController();
  final emailController=TextEditingController();

  bool isLoading=false;

  void register()async{
    setState(() {
      isLoading=true;
    });
    final res=await ApiService.post('register.php',{
      'username':usernameController.text,
      'password':passwordController.text,
      'email':emailController.text,
    });
    setState(() {
      isLoading=false;
    });
    if(res['status'] == 'success'){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text('Registration Successful'))
      );
      Navigator.pop(context);
  }else{
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content:Text('Registration Failed'))
    );
  }
}
@override
Widget build(BuildContext contex){
  return Scaffold(
    appBar: AppBar(
      title: Text('register Page'),
      centerTitle: true,
    ),
    body:Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children:[
              TextField(
            controller:emailController,
            decoration:InputDecoration(labelText:'Email'),
          ),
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
          isLoading? CircularProgressIndicator(): ElevatedButton(
            onPressed:register,child:Text("Register"))
      
        ]
      ),
    

    )
  );
}
}
