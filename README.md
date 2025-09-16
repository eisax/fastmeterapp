# FastMeter Energy Monitor App

A Flutter-based energy monitoring application for ESP32 devices that provides real-time monitoring of voltage, current, power, and energy consumption with relay control capabilities.

## Features

### 🔋 Real-time Monitoring
- **Live Readings**: Voltage (V), Current (A), Power (W)
- **System Status**: Online/Offline status and uptime tracking
- **Energy Level**: Remaining energy percentage with visual progress bar
- **Auto-refresh**: Updates every 2 seconds automatically

### 📊 Data Visualization
- **Historical Charts**: Interactive line charts for voltage, current, and power
- **Tabbed Interface**: Easy switching between different data types
- **Real-time Updates**: Charts update automatically with new data
- **Touch Interaction**: Tap charts to see detailed values and timestamps

### 🎛️ System Control
- **Relay Control**: Toggle relay ON/OFF with visual switch
- **Smart Controls**: Automatically disabled when energy is low or system is offline
- **Recharge Function**: One-tap system recharge capability
- **Status Indicators**: Clear visual feedback for all system states

### ⚙️ Configuration
- **IP Configuration**: Easy ESP32 device IP address setup
- **Connection Testing**: Built-in connectivity testing
- **Modular Settings**: Expandable settings screen for future features

## Architecture

### 🏗️ Clean Architecture
```
lib/
├── models/           # Data models and entities
├── services/         # API communication layer
├── providers/        # State management (Provider pattern)
├── screens/          # UI screens
├── widgets/          # Reusable UI components
└── main.dart        # App entry point
```

### 🔄 State Management
- **Provider Pattern**: Centralized state management
- **Automatic Polling**: Background data fetching every 2 seconds
- **Error Handling**: Comprehensive error states and user feedback
- **Loading States**: Visual indicators for all async operations

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- ESP32 device with REST API endpoints

### Installation

1. **Clone or extract the project**
   ```bash
   cd fastmeterapp
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure ESP32 IP Address**
   - Open `lib/services/esp32_service.dart`
   - Change the `_baseUrl` to match your ESP32 IP:
   ```dart
   static const String _baseUrl = 'http://YOUR_ESP32_IP';
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

## ESP32 API Endpoints

Your ESP32 device should implement the following REST API endpoints:

### Reading Endpoints
- `GET /voltage` → Returns `{"voltage": 12.5}`
- `GET /current` → Returns `{"current": 2.3}`
- `GET /power` → Returns `{"power": 28.75}`
- `GET /status` → Returns `{"status": true}`
- `GET /uptime` → Returns `{"uptime": 3600}`
- `GET /energy` → Returns `{"energy": 75.5}`

### Control Endpoints
- `POST /relay/on` → Turn relay ON
- `POST /relay/off` → Turn relay OFF
- `POST /recharge` → Recharge system

## Configuration

### Changing ESP32 IP Address
1. Open the app and go to **Settings**
2. Enter your ESP32 IP address in the connection settings
3. Tap **Test Connection** to verify connectivity
4. The app will automatically use the new IP for all requests

### Customization Options
- **Polling Interval**: Modify in `providers/energy_provider.dart`
- **Chart History**: Adjust `_maxHistoryPoints` in the provider
- **Timeouts**: Configure in `services/esp32_service.dart`

## UI Components

### Dashboard Screen
- **Quick Stats Cards**: Real-time voltage, current, and power
- **Energy Progress Bar**: Visual energy level with percentage
- **Historical Charts**: Tabbed charts with touch interaction
- **Relay Control**: Toggle switch with status indicators
- **System Information**: Status, uptime, and connection info

### Settings Screen
- **Connection Settings**: ESP32 IP configuration and testing
- **System Information**: Live connection status and statistics
- **App Settings**: Future expansion placeholder
- **About Section**: App version and developer information

## Error Handling

### Connection Issues
- **Offline Detection**: Automatic detection of connection loss
- **Error Messages**: Clear user feedback for all error states
- **Retry Logic**: Automatic retry for failed requests
- **Fallback States**: Graceful handling of missing data

### System States
- **Low Energy Warning**: Visual alerts when energy is below 20%
- **Critical Energy**: System lockdown when energy reaches 0%
- **Offline Mode**: Disabled controls when system is unreachable

## Development

### Adding New Features
1. **Models**: Add new data structures in `models/models.dart`
2. **Services**: Extend `ESP32Service` for new API endpoints
3. **State**: Update `EnergyProvider` for new state management
4. **UI**: Create widgets in `widgets/` or screens in `screens/`

### Dependencies Used
- `provider: ^6.1.1` - State management
- `http: ^1.1.0` - HTTP requests
- `fl_chart: ^0.65.0` - Chart visualization

## Troubleshooting

### Common Issues

1. **Connection Failed**
   - Verify ESP32 IP address is correct
   - Ensure device is on the same network
   - Check if ESP32 web server is running

2. **No Data Showing**
   - Check ESP32 API endpoints are responding
   - Verify JSON response format matches expected structure
   - Look for error messages in the app

3. **Charts Not Updating**
   - Ensure automatic polling is enabled
   - Check if device has sufficient data points
   - Verify chart tab is selected

### Debug Mode
Enable debug mode by setting `debugShowCheckedModeBanner: true` in `main.dart` for additional development information.

## License

MIT License - Feel free to use and modify for your projects.

## Support

For issues and feature requests, please check the ESP32 device connectivity and API endpoint responses first, as most issues are related to device configuration rather than the app itself.