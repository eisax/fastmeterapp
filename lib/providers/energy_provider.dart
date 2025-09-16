import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/esp32_service.dart';

class EnergyProvider extends ChangeNotifier {
  final ESP32Service _esp32Service = ESP32Service();
  Timer? _pollingTimer;

  // Current readings
  EnergyReading? _currentReading;
  SystemState _systemState = SystemState(
    isOnline: false,
    relayStatus: false,
    energyPercentage: 0.0,
  );

  // Historical data for charts (keep last 50 points)
  final List<ChartDataPoint> _voltageHistory = [];
  final List<ChartDataPoint> _currentHistory = [];
  final List<ChartDataPoint> _powerHistory = [];
  static const int _maxHistoryPoints = 50;

  // Loading and error states
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  EnergyReading? get currentReading => _currentReading;
  SystemState get systemState => _systemState;
  List<ChartDataPoint> get voltageHistory => List.unmodifiable(_voltageHistory);
  List<ChartDataPoint> get currentHistory => List.unmodifiable(_currentHistory);
  List<ChartDataPoint> get powerHistory => List.unmodifiable(_powerHistory);
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isSystemOnline => _systemState.isOnline;
  bool get canControlRelay =>
      _systemState.isOnline && _systemState.energyPercentage > 0;

  // Initialize and start polling
  void initialize() {
    startPolling();
  }

  // Start automatic polling every 2 seconds
  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchAllReadings();
    });
    // Fetch initial data
    _fetchAllReadings();
  }

  // Stop polling
  void stopPolling() {
    _pollingTimer?.cancel();
  }

  // Fetch all readings from ESP32
  Future<void> _fetchAllReadings() async {
    try {
      _setLoading(true);
      _clearError();

      final reading = await _esp32Service.getAllReadings();
      _currentReading = reading;

      // Update system state
      _systemState = _systemState.copyWith(
        isOnline: true,
        energyPercentage: reading.energy,
      );

      // Add to history
      _addToHistory(reading);

      notifyListeners();
    } catch (e) {
      _setError('Failed to fetch readings: $e');
      _systemState = _systemState.copyWith(
        isOnline: false,
        lastError: e.toString(),
      );
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Add reading to historical data
  void _addToHistory(EnergyReading reading) {
    final timestamp = reading.timestamp;

    // Add voltage data point
    _voltageHistory
        .add(ChartDataPoint(time: timestamp, value: reading.voltage));
    if (_voltageHistory.length > _maxHistoryPoints) {
      _voltageHistory.removeAt(0);
    }

    // Add current data point
    _currentHistory
        .add(ChartDataPoint(time: timestamp, value: reading.current));
    if (_currentHistory.length > _maxHistoryPoints) {
      _currentHistory.removeAt(0);
    }

    // Add power data point
    _powerHistory.add(ChartDataPoint(time: timestamp, value: reading.power));
    if (_powerHistory.length > _maxHistoryPoints) {
      _powerHistory.removeAt(0);
    }
  }

  // Control relay
  Future<bool> toggleRelay() async {
    if (!canControlRelay) {
      _setError('Cannot control relay: System offline or no energy');
      return false;
    }

    try {
      _setLoading(true);
      _clearError();

      bool success;
      if (_systemState.relayStatus) {
        success = await _esp32Service.turnRelayOff();
      } else {
        success = await _esp32Service.turnRelayOn();
      }

      if (success) {
        _systemState = _systemState.copyWith(
          relayStatus: !_systemState.relayStatus,
        );
        notifyListeners();
        return true;
      } else {
        _setError('Failed to toggle relay');
        return false;
      }
    } catch (e) {
      _setError('Error toggling relay: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Recharge system with payment
  Future<bool> processRecharge({
    required String cardNumber,
    required double amount,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final success = await _esp32Service.processRecharge(
        cardNumber: cardNumber,
        amount: amount,
      );

      if (success) {
        // Immediately fetch updated readings after recharge
        await _fetchAllReadings();
        return true;
      } else {
        _setError('Failed to process recharge');
        return false;
      }
    } catch (e) {
      _setError('Error processing recharge: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Legacy recharge system (without payment)
  Future<bool> rechargeSystem() async {
    try {
      _setLoading(true);
      _clearError();

      final success = await _esp32Service.rechargeSystem();

      if (success) {
        // Immediately fetch updated readings after recharge
        await _fetchAllReadings();
        return true;
      } else {
        _setError('Failed to recharge system');
        return false;
      }
    } catch (e) {
      _setError('Error recharging system: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Test connection
  Future<bool> testConnection() async {
    try {
      _setLoading(true);
      _clearError();

      final isConnected = await _esp32Service.testConnection();

      _systemState = _systemState.copyWith(isOnline: isConnected);
      notifyListeners();

      return isConnected;
    } catch (e) {
      _setError('Connection test failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (!loading) notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
  }

  // Format uptime as human readable string
  String getFormattedUptime() {
    if (_currentReading == null) return '0s';

    final uptime = _currentReading!.uptime;
    final hours = uptime ~/ 3600;
    final minutes = (uptime % 3600) ~/ 60;
    final seconds = uptime % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
