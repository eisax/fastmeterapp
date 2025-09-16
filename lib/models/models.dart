class EnergyReading {
  final double voltage;
  final double current;
  final double power;
  final bool status;
  final int uptime;
  final double energy;
  final DateTime timestamp;

  EnergyReading({
    required this.voltage,
    required this.current,
    required this.power,
    required this.status,
    required this.uptime,
    required this.energy,
    required this.timestamp,
  });

  factory EnergyReading.fromJson(Map<String, dynamic> json) {
    return EnergyReading(
      voltage: json['voltage']?.toDouble() ?? 0.0,
      current: json['current']?.toDouble() ?? 0.0,
      power: json['power']?.toDouble() ?? 0.0,
      status: json['status'] ?? false,
      uptime: json['uptime']?.toInt() ?? 0,
      energy: json['energy']?.toDouble() ?? 0.0,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voltage': voltage,
      'current': current,
      'power': power,
      'status': status,
      'uptime': uptime,
      'energy': energy,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class ChartDataPoint {
  final DateTime time;
  final double value;

  ChartDataPoint({
    required this.time,
    required this.value,
  });
}

class SystemState {
  final bool isOnline;
  final bool relayStatus;
  final double energyPercentage;
  final String lastError;

  SystemState({
    required this.isOnline,
    required this.relayStatus,
    required this.energyPercentage,
    this.lastError = '',
  });

  SystemState copyWith({
    bool? isOnline,
    bool? relayStatus,
    double? energyPercentage,
    String? lastError,
  }) {
    return SystemState(
      isOnline: isOnline ?? this.isOnline,
      relayStatus: relayStatus ?? this.relayStatus,
      energyPercentage: energyPercentage ?? this.energyPercentage,
      lastError: lastError ?? this.lastError,
    );
  }
}

class PaymentTransaction {
  final String cardNumber;
  final String cardType;
  final double amount;
  final DateTime timestamp;
  final String transactionId;
  final bool isSuccessful;

  PaymentTransaction({
    required this.cardNumber,
    required this.cardType,
    required this.amount,
    required this.timestamp,
    required this.transactionId,
    required this.isSuccessful,
  });

  Map<String, dynamic> toJson() {
    return {
      'cardNumber': cardNumber,
      'cardType': cardType,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'transactionId': transactionId,
      'isSuccessful': isSuccessful,
    };
  }

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      cardNumber: json['cardNumber'] ?? '',
      cardType: json['cardType'] ?? '',
      amount: json['amount']?.toDouble() ?? 0.0,
      timestamp:
          DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      transactionId: json['transactionId'] ?? '',
      isSuccessful: json['isSuccessful'] ?? false,
    );
  }
}
