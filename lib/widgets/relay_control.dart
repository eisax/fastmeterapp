import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/energy_provider.dart';

class RelayControl extends StatelessWidget {
  const RelayControl({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EnergyProvider>(
      builder: (context, provider, child) {
        final isRelayOn = provider.systemState.relayStatus;
        final canControl = provider.canControlRelay;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.power_settings_new,
                      color: isRelayOn ? Colors.green : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Relay Control',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${isRelayOn ? "ON" : "OFF"}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isRelayOn
                                ? Colors.green[700]
                                : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (!canControl)
                          Text(
                            provider.systemState.energyPercentage <= 0
                                ? 'No energy - cannot control'
                                : 'System offline',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red[600],
                            ),
                          ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: canControl
                            ? (isRelayOn ? Colors.green : Colors.grey[300])
                            : Colors.grey[200],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          onTap: canControl && !provider.isLoading
                              ? () => provider.toggleRelay()
                              : null,
                          child: Container(
                            width: 60,
                            height: 34,
                            padding: const EdgeInsets.all(2),
                            child: Stack(
                              children: [
                                AnimatedAlign(
                                  alignment: isRelayOn
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  duration: const Duration(milliseconds: 200),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: canControl
                                          ? Colors.white
                                          : Colors.grey[400],
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: provider.isLoading
                                        ? const Padding(
                                            padding: EdgeInsets.all(6.0),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Icon(
                                            isRelayOn
                                                ? Icons.power
                                                : Icons.power_off,
                                            size: 16,
                                            color: canControl
                                                ? (isRelayOn
                                                    ? Colors.green
                                                    : Colors.grey[600])
                                                : Colors.grey[400],
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!canControl)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber,
                            color: Colors.orange[600], size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Relay control disabled. ${provider.systemState.energyPercentage <= 0 ? "Recharge system to enable controls." : "Check system connection."}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
