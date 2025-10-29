import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "8bfdb9fb1c4ef4c4f3c5df69307d36a2";

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Không thể lấy dữ liệu thời tiết");
    }
  }
}
