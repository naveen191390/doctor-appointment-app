import 'dart:convert';

import 'package:doctor_appoinment/model/speciality_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final String apiUrl =
      "https://appointment-app-1-yxpa.onrender.com/api/specialists";

  Future<List<Specialists>> fetchPets() async {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => Specialists.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load pets');
    }
  }
}
