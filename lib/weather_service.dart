import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String _apiKey = '9c46b14ca5765d191eb87f68e8b4ea69';

  // Current weather
  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=-33.9857466&lon=18.4930104&appid=9c46b14ca5765d191eb87f68e8b4ea69&units=metric');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load weather data: ${response.statusCode}');
    }
  }

  // 5-day forecast aggregated to daily
  Future<List<Map<String, dynamic>>> get5DayForecast(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=-33.9857466&lon=18.4930104&appid=9c46b14ca5765d191eb87f68e8b4ea69&units=metric');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];

      // Group by day and get daily averages
      Map<String, Map<String, dynamic>> dailyForecasts = {};

      for (var item in list) {
        String date = item['dt_txt'].split(' ')[0];
        double temp = (item['main']['temp'] as num).toDouble();
        String condition = item['weather'][0]['main'];

        if (!dailyForecasts.containsKey(date)) {
          dailyForecasts[date] = {
            'temp_min': temp,
            'temp_max': temp,
            'condition': condition,
            'count': 1,
            'sum_temp': temp,
            'pop': item['pop'] ?? 0,
          };
        } else {
          var day = dailyForecasts[date]!;
          day['temp_min'] = (day['temp_min'] as double) < temp ? day['temp_min'] : temp;
          day['temp_max'] = (day['temp_max'] as double) > temp ? day['temp_max'] : temp;
          day['sum_temp'] = (day['sum_temp'] as double) + temp;
          day['count'] = (day['count'] as int) + 1;
          if (item['pop'] != null && (day['pop'] as double) < (item['pop'] as double)) {
            day['pop'] = item['pop'];
          }
        }
      }

      // Calculate averages and format
      List<Map<String, dynamic>> result = [];
      dailyForecasts.forEach((date, data) {
        result.add({
          'date': date,
          'temp_min': data['temp_min'],
          'temp_max': data['temp_max'],
          'condition': data['condition'],
          'temp_avg': data['sum_temp'] / data['count'],
          'pop': data['pop'],
        });
      });

      return result.take(10).toList();
    } else {
      throw Exception('Failed to load forecast data: ${response.statusCode}');
    }
  }
}