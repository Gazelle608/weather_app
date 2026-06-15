import 'dart:math';

class MicroclimateAdvice {
  static String getAdvice(
      double temperature,
      double humidity,
      double windSpeed,
      String condition,
      DateTime currentTime,
      ) {
    // Calculate feels-like
    double feelsLike = calculateFeelsLikeStatic(temperature, humidity, windSpeed);
    double tempGap = (feelsLike - temperature).abs();

    List<String> insights = [];

    if (tempGap > 3) {
      if (feelsLike > temperature) {
        insights.add("⚠️ Feels ${tempGap.toStringAsFixed(1)}° warmer than actual! High humidity is trapping heat.");
      } else {
        insights.add("⚠️ Feels ${tempGap.toStringAsFixed(1)}° colder! Wind chill is significant today.");
      }
    }

    if (humidity > 80) {
      insights.add("💧 High humidity - your hair might frizz today");
    }

    if (windSpeed > 15) {
      insights.add("💨 Windy - secure loose outdoor items");
    }

    if (condition.toLowerCase().contains('rain') && temperature > 25) {
      insights.add("🌧️ Hot rain - expect steam rising from pavement");
    }

    if (currentTime.hour > 18 && temperature < 10) {
      insights.add("❄️ Evening freeze risk - cover sensitive plants");
    }

    if (insights.isEmpty) {
      return "☀️ Perfect weather conditions today";
    }

    return insights.join("\n");
  }

  static double calculateFeelsLikeStatic(double temp, double humidity, double windSpeed) {
    // Heat index calculation (simplified)
    if (temp >= 27) {
      double heatIndex = -8.78469475556 +
          1.61139411 * temp +
          2.33854883889 * humidity -
          0.14611605 * temp * humidity -
          0.012308094 * temp * temp -
          0.0164248277778 * humidity * humidity +
          0.002211732 * temp * temp * humidity +
          0.00072546 * temp * humidity * humidity -
          0.000003582 * temp * temp * humidity * humidity;
      return heatIndex;
    }

    // Wind chill calculation
    if (temp <= 10 && windSpeed > 1.5) {
      double windChill = 13.12 + 0.6215 * temp -
          11.37 * pow(windSpeed, 0.16) +
          0.3965 * temp * pow(windSpeed, 0.16);
      return windChill;
    }

    return temp;
  }
}

class PocketMeteorologist {
  static String getPackingAdvice(
      double highTemp,
      double lowTemp,
      String condition,
      double rainProbability,
      ) {
    List<String> items = [];

    if (highTemp - lowTemp > 12) {
      items.add("🌡️ Dress in layers (large temp swing)");
    }

    if (rainProbability > 0.3) {
      items.add("☔ Bring umbrella");
    }

    if (condition.toLowerCase().contains('cloud') && highTemp < 20) {
      items.add("🧥 Grab a jacket");
    }

    if (highTemp > 28) {
      items.add("💧 Bring water bottle");
    }

    if (items.isEmpty) {
      return "Standard clothing works today";
    }

    return "📦 Pack: ${items.join(', ')}";
  }
}

class WeatherReaction {
  static String getActivityRecommendation(String condition, double temp) {
    if (condition.toLowerCase().contains('rain') && temp > 15) {
      return "🎬 Perfect day for a movie marathon indoors";
    }

    if (condition.toLowerCase().contains('clear') && temp > 20 && temp < 30) {
      return "🏃 Great for outdoor run or hike";
    }

    if (temp < 5) {
      return "☕ Stay in, make hot chocolate";
    }

    if (condition.toLowerCase().contains('snow')) {
      return "⛄ Build a snowman!";
    }

    return "😊 Enjoy the weather however you like";
  }
}