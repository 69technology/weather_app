import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'hourly_forecast_item.dart';
import 'additional_info_item.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weatherData;
  
  // Your API key (keep it secure in production)
  final String openweatherAPIkey = "76573f1ae68aa7541c60c06b260ba583";
  final String cityName = "Lagos";

  @override
  void initState() {
    super.initState(); // Fixed: was "initstate()"
    weatherData = getCurrentWeather();
  }

  // Fixed and completed API function
  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      // Get current weather
      final currentResponse = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$cityName&APPID=$openweatherAPIkey&units=metric'
        ),
      );

      // Get forecast data
      final forecastResponse = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&APPID=$openweatherAPIkey&units=metric'
        ),
      );

      if (currentResponse.statusCode == 200 && forecastResponse.statusCode == 200) {
        return {
          'current': jsonDecode(currentResponse.body),
          'forecast': jsonDecode(forecastResponse.body),
        };
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Function to get appropriate weather icon
  IconData getWeatherIcon(String weatherMain) {
    switch (weatherMain.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny;
      case 'clouds':
        return Icons.wb_cloudy;
      case 'rain':
        return Icons.grain;
      case 'drizzle':
        return Icons.grain;
      case 'thunderstorm':
        return Icons.flash_on;
      case 'snow':
        return Icons.ac_unit;
      case 'mist':
      case 'fog':
      case 'haze':
        return Icons.blur_on;
      default:
        return Icons.wb_cloudy;
    }
  }

  // Function to get weather color
  Color getWeatherColor(String weatherMain) {
    switch (weatherMain.toLowerCase()) {
      case 'clear':
        return Colors.orange;
      case 'clouds':
        return Colors.grey.shade600;
      case 'rain':
      case 'drizzle':
        return Colors.blue.shade700;
      case 'thunderstorm':
        return Colors.deepPurple;
      case 'snow':
        return Colors.lightBlue;
      default:
        return Colors.blueGrey;
    }
  }

  // Function to format temperature
  String formatTemperature(double temp) {
    return '${temp.round()}°C';
  }

  // Function to format time for hourly forecast
  String formatTime(int timestamp) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${dateTime.hour.toString().padLeft(2, '0')}:00';
  }

  // Function to get hourly forecast data
  List<Map<String, dynamic>> getHourlyForecast(Map<String, dynamic> forecast) {
    List<Map<String, dynamic>> hourlyData = [];
    var forecastList = forecast['list'] as List;
    
    // Get next 4 time periods
    for (int i = 0; i < 4 && i < forecastList.length; i++) {
      var item = forecastList[i];
      hourlyData.add({
        'time': formatTime(item['dt']),
        'temperature': formatTemperature(item['main']['temp'].toDouble()),
        'icon': getWeatherIcon(item['weather'][0]['main']),
      });
    }
    
    return hourlyData;
  }

  // Refresh function
  void refreshWeather() {
    setState(() {
      weatherData = getCurrentWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text(
          'Weather App',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: refreshWeather, // Added refresh functionality
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: weatherData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Loading state with CircularProgressIndicator
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Loading weather data...',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            // Error state
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: refreshWeather,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            // Success state - display weather data
            final data = snapshot.data!;
            final current = data['current'];
            final forecast = data['forecast'];
            final hourlyForecast = getHourlyForecast(forecast);
            final time = DateTime.now().toLocal().toString().split(' ')[1].substring(0, 5);

            // Extract current weather data
            final currentTemp = current['main']['temp'].toDouble();
            final currentSky = current['weather'][0]['main'];
            final currentDescription = current['weather'][0]['description'];
            final humidity = current['main']['humidity'];
            final windSpeed = current['wind']['speed'].toDouble();
            final pressure = current['main']['pressure'];

            final weatherIcon = getWeatherIcon(currentSky);
            final weatherColor = getWeatherColor(currentSky);

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Weather Card
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  weatherColor.withOpacity(0.7),
                                  Colors.black.withOpacity(0.5),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            height: 200,
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Current Weather',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$cityName, NG',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Temperature and weather condition in a row
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        formatTemperature(currentTemp), // Fixed: removed 'currentSky,' and '°K'
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      // Weather icon and condition
                                      Column(
                                        children: [
                                          Icon(
                                            weatherIcon, // Dynamic icon
                                            size: 24,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            currentSky, // Dynamic weather condition
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Hourly Forecast',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: hourlyForecast.map((hour) {
                        return HourlyForecastItem(
                          time: hour['time'],
                          icon: hour['icon'],
                          temperature: hour['temperature'],
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'Additional Information',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AdditionalInfoItem(
                        icon: Icons.water_drop,
                        label: 'Humidity',
                        value: '$humidity%', // Dynamic humidity
                      ),
                      AdditionalInfoItem(
                        icon: Icons.air,
                        label: 'Wind',
                        value: '${(windSpeed * 3.6).round()} km/h', // Dynamic wind speed (converted from m/s to km/h)
                      ),
                      AdditionalInfoItem(
                        icon: Icons.speed,
                        label: 'Pressure',
                        value: '$pressure hPa', // Dynamic pressure
                      ),
                    ],
                  ),
                ],
              ),
            );
          } else {
            return const Center(
              child: Text(
                'No weather data available',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}