import 'package:flutter/material.dart';
import '../services/weather_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _controller = TextEditingController(
    text: "Ho Chi Minh",
  );

  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;

  Future<void> _fetchWeather() async {
    final city = _controller.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên thành phố')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _weatherData = null;
    });

    try {
      final data = await _weatherService.fetchWeather(city);
      setState(() => _weatherData = data);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi lấy dữ liệu: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildWeatherCard() {
    if (_weatherData == null) return const SizedBox.shrink();

    final name = _weatherData!['name'] ?? 'Unknown';
    final main = _weatherData!['main'] ?? {};
    final temp = main['temp']?.toDouble();
    final humidity = main['humidity'];
    final weatherList = _weatherData!['weather'] as List<dynamic>?;
    final weather0 = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0]
        : null;
    final description = weather0 != null ? (weather0['description'] ?? '') : '';
    final icon = weather0 != null ? (weather0['icon'] ?? '') : '';

    final iconUrl = icon.isNotEmpty
        ? 'https://openweathermap.org/img/wn/$icon@2x.png'
        : null;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          children: [
            if (iconUrl != null)
              Image.network(iconUrl, width: 80, height: 80, fit: BoxFit.cover)
            else
              const SizedBox(width: 80, height: 80),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (temp != null)
                    Text(
                      '${temp.toStringAsFixed(1)}°C',
                      style: const TextStyle(fontSize: 18),
                    ),
                  if (description.isNotEmpty) Text(description),
                  const SizedBox(height: 6),
                  if (humidity != null) Text('Độ ẩm: $humidity%'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather App'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _fetchWeather(),
                decoration: InputDecoration(
                  labelText: 'Nhập tên thành phố',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _fetchWeather,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _fetchWeather,
                icon: const Icon(Icons.cloud),
                label: const Text('Lấy thời tiết'),
              ),
              const SizedBox(height: 20),
              if (_isLoading) const CircularProgressIndicator(),
              if (!_isLoading) _buildWeatherCard(),
              const SizedBox(height: 8),
              const Spacer(),
              const Text(
                'Dữ liệu lấy từ OpenWeatherMap',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
