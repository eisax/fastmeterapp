import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/models.dart';

class ESP32Service {
  static const String _baseUrl =
      'http://192.168.100.117'; // Change this to your ESP32 IP
  static const Duration _timeout = Duration(seconds: 5);

  // Get voltage reading
  Future<double> getVoltage() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/voltage'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return double.tryParse(response.body.trim()) ?? 0.0;
      } else {
        throw Exception('Failed to get voltage: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting voltage: $e');
    }
  }

  // Get current reading
  Future<double> getCurrent() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/current'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return double.tryParse(response.body.trim()) ?? 0.0;
      } else {
        throw Exception('Failed to get current: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting current: $e');
    }
  }

  // Get power reading
  Future<double> getPower() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/power'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return double.tryParse(response.body.trim()) ?? 0.0;
      } else {
        throw Exception('Failed to get power: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting power: $e');
    }
  }

  // Get system status
  Future<bool> getStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/status'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final body = response.body.trim().toUpperCase();
        // ESP32 returns "ON" or "OFF"
        return body == 'ON';
      } else {
        throw Exception('Failed to get status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting status: $e');
    }
  }

  // Get system uptime
  Future<int> getUptime() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/uptime'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return int.tryParse(response.body.trim()) ?? 0;
      } else {
        throw Exception('Failed to get uptime: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting uptime: $e');
    }
  }

  // Get remaining energy
  Future<double> getEnergy() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/energy'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return double.tryParse(response.body.trim()) ?? 0.0;
      } else {
        throw Exception('Failed to get energy: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting energy: $e');
    }
  }

  // Turn relay ON
  Future<bool> turnRelayOn() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/relay/on'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error turning relay on: $e');
    }
  }

  // Turn relay OFF
  Future<bool> turnRelayOff() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/relay/off'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error turning relay off: $e');
    }
  }

  // Recharge system
  Future<bool> rechargeSystem() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/recharge'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error recharging system: $e');
    }
  }

  // Get all readings at once for efficiency
  Future<EnergyReading> getAllReadings() async {
    try {
      // For better performance, we could make parallel requests
      final results = await Future.wait([
        getVoltage(),
        getCurrent(),
        getPower(),
        getStatus(),
        getUptime(),
        getEnergy(),
      ]);

      return EnergyReading(
        voltage: results[0] as double,
        current: results[1] as double,
        power: results[2] as double,
        status: results[3] as bool,
        uptime: results[4] as int,
        energy: results[5] as double,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Error getting all readings: $e');
    }
  }

  // Test connection to ESP32
  Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/status'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Simulate payment processing
  Future<PaymentTransaction> simulatePayment({
    required String cardNumber,
    required double amount,
  }) async {
    try {
      // Simulate processing delay
      await Future.delayed(const Duration(seconds: 2));

      // Determine card type
      String cardType = 'Unknown';
      if (cardNumber.startsWith('4')) {
        cardType = 'Visa';
      } else if (cardNumber.startsWith('5') || cardNumber.startsWith('2')) {
        cardType = 'Mastercard';
      } else if (cardNumber.startsWith('3')) {
        cardType = 'American Express';
      }

      // Simulate payment success (90% success rate)
      final random = Random();
      final isSuccessful = random.nextDouble() > 0.1;

      // Generate transaction ID
      final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';

      return PaymentTransaction(
        cardNumber: cardNumber,
        cardType: cardType,
        amount: amount,
        timestamp: DateTime.now(),
        transactionId: transactionId,
        isSuccessful: isSuccessful,
      );
    } catch (e) {
      throw Exception('Payment simulation failed: $e');
    }
  }

  // Process recharge with payment and post to server
  Future<bool> processRecharge({
    required String cardNumber,
    required double amount,
  }) async {
    try {
      // Step 1: Simulate payment
      final payment = await simulatePayment(
        cardNumber: cardNumber,
        amount: amount,
      );

      if (!payment.isSuccessful) {
        throw Exception('Payment failed. Please try again.');
      }

      // Step 2: Trigger ESP32 recharge
      final rechargeSuccess = await rechargeSystem();

      if (!rechargeSuccess) {
        throw Exception('Recharge failed. Please try again.');
      }

      // Step 3: Post transaction data to server
      await postTransactionToServer(payment);

      return true;
    } catch (e) {
      throw Exception('Recharge process failed: $e');
    }
  }

  // Post transaction data to server
  Future<bool> postTransactionToServer(PaymentTransaction transaction) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/transaction'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(transaction.toJson()),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      // Log error but don't fail the recharge process
      print('Failed to post transaction to server: $e');
      return false;
    }
  }

  // Validate card number format
  bool isValidCardNumber(String cardNumber) {
    // Remove spaces and non-digits
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Check length (13-19 digits)
    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }

    // Luhn algorithm validation
    return _luhnCheck(cleaned);
  }

  // Luhn algorithm for card validation
  bool _luhnCheck(String cardNumber) {
    int sum = 0;
    bool alternate = false;

    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cardNumber[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return (sum % 10) == 0;
  }

  // Get card type from number
  String getCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');

    if (cleaned.startsWith('4')) {
      return 'Visa';
    } else if (cleaned.startsWith('5') || cleaned.startsWith('2')) {
      return 'Mastercard';
    } else if (cleaned.startsWith('3')) {
      return 'American Express';
    } else if (cleaned.startsWith('6')) {
      return 'Discover';
    }

    return 'Unknown';
  }

  // Set base URL for different ESP32 devices
  static String baseUrl = _baseUrl;
  static void setBaseUrl(String url) {
    baseUrl = url;
  }
}
