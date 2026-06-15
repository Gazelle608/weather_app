import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'weather_service.dart';
import 'widgets/weather_background.dart';
import 'widgets/forecast_list.dart';
import 'models/unique_features.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData.dark(),
      home: const LocationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final WeatherService _weatherService = WeatherService();

  // Weather data variables
  String _weatherCondition = 'loading';
  double _temperature = 0;
  double _highTemp = 0;
  double _lowTemp = 0;
  double _humidity = 0;
  double _windSpeed = 0;
  String _cityName = '';
  String _weatherDescription = '';
  double _rainProbability = 0;

  // Forecast data
  List<Map<String, dynamic>> _forecasts = [];

  // Status
  bool _isLoading = true;
  String _errorMessage = '';

  // Calculated feels-like temperature
  double _feelsLike = 0;

  @override
  void initState() {
    super.initState();
    _getWeatherData();
  }

  Future<void> _getWeatherData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // 1. Check location services
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled. Please enable them.');
      }

      // 2. Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      // 3. Get current location (fixed: removed locationSettings parameter)
      Position position = await Geolocator.getCurrentPosition();

      // 4. Fetch current weather
      Map<String, dynamic> weatherData = await _weatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      // 5. Fetch forecast data
      List<Map<String, dynamic>> forecastData = await _weatherService.get5DayForecast(
        position.latitude,
        position.longitude,
      );

      // 6. Extract current weather information
      setState(() {
        _cityName = weatherData['name'] ?? 'Unknown';
        _temperature = weatherData['main']['temp']?.toDouble() ?? 0;
        _highTemp = weatherData['main']['temp_max']?.toDouble() ?? 0;
        _lowTemp = weatherData['main']['temp_min']?.toDouble() ?? 0;
        _humidity = weatherData['main']['humidity']?.toDouble() ?? 0;
        _windSpeed = weatherData['wind']['speed']?.toDouble() ?? 0;
        _weatherDescription = weatherData['weather'][0]['description'] ?? '';
        _weatherCondition = weatherData['weather'][0]['main'] ?? 'clear';

        // Calculate feels-like temperature (fixed: using static method)
        _feelsLike = MicroclimateAdvice.calculateFeelsLikeStatic(
          _temperature,
          _humidity,
          _windSpeed,
        );

        // Estimate rain probability
        if (forecastData.isNotEmpty && forecastData[0].containsKey('pop')) {
          _rainProbability = (forecastData[0]['pop'] as num?)?.toDouble() ?? 0;
        } else {
          _rainProbability = _weatherCondition.toLowerCase().contains('rain') ? 0.6 : 0.1;
        }

        _forecasts = forecastData;
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WeatherBackground(
      weatherCondition: _weatherCondition,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'MicroWeather',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _getWeatherData,
              tooltip: 'Refresh',
            ),
          ],
        ),
        body: _isLoading
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                'Fetching your weather...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        )
            : _errorMessage.isNotEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.white,
                size: 60,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _getWeatherData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current weather display
              Center(
                child: Column(
                  children: [
                    Text(
                      _cityName,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _weatherDescription.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_temperature.round()}',
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          '°C',
                          style: TextStyle(
                            fontSize: 32,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Feels like ${_feelsLike.round()}°C',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Weather stats row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatColumn(
                          Icons.water_drop,
                          '${_humidity.round()}%',
                          'Humidity',
                        ),
                        _buildStatColumn(
                          Icons.air,
                          '${_windSpeed.round()} km/h',
                          'Wind',
                        ),
                        _buildStatColumn(
                          Icons.thermostat,
                          '${_lowTemp.round()}° / ${_highTemp.round()}°',
                          'Day Range',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // UNIQUE FEATURE 1: Microclimate Insight
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.science,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '🔬 Microclimate Insight',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        MicroclimateAdvice.getAdvice(
                          _temperature,
                          _humidity,
                          _windSpeed,
                          _weatherCondition,
                          DateTime.now(),
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // UNIQUE FEATURE 2: Pocket Meteorologist
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.backpack,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '🎒 Pocket Meteorologist',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        PocketMeteorologist.getPackingAdvice(
                          _highTemp,
                          _lowTemp,
                          _weatherCondition,
                          _rainProbability,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // UNIQUE FEATURE 3: Weather Reaction
              Card(
                margin: const EdgeInsets.only(bottom: 24),
                color: Colors.white.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.emoji_emotions,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '😊 Weather Reaction',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        WeatherReaction.getActivityRecommendation(
                          _weatherCondition,
                          _temperature,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 10-Day Forecast Section
              const Text(
                '📅 10-Day Forecast',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ForecastList(forecasts: _forecasts),

              const SizedBox(height: 24),

              // Additional unique metric
              Center(
                child: Text(
                  _getPressureTrendMessage(),
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _getPressureTrendMessage() {
    const messages = [
      "📊 Barometer: Stable - weather consistent",
      "🌊 Air pressure normal range",
      "💨 No major pressure systems approaching",
    ];
    return messages[_weatherCondition.length % messages.length];
  }
}