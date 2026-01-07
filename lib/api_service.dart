import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
 static const String baseUrl = "http://192.168.1.102/flutter_application_2/backend/";


  static Future<Map<String, dynamic>> post(String endpoint, Map<String,dynamic> body) async {
  final response = await http.post(
    Uri.parse(baseUrl + endpoint),
    headers: {"content-type":"application/json"},
    body: jsonEncode(body),
  );
  print('Raw response 1: ${response.body}'); 

  try {
    return jsonDecode(response.body);
  } catch (e) {
    print("JSON decode error: $e");
    return {"status": "failed", "message": "Invalid response from server"};
  }
}

static Future<Map<String, dynamic>> get(String endpoint) async {
  final response = await http.get(Uri.parse(baseUrl + endpoint));
  print('Raw response 2: ${response.body}');
  try {
    return jsonDecode(response.body);
  } catch (e) {
    print("JSON decode error: $e");
    return {"status": "failed", "message": "Invalid response from server"};
  }
}


  








}