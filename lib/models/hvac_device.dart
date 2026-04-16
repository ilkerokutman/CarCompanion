import 'dart:async';
import 'package:flutter/foundation.dart';

class HvacDevice extends ChangeNotifier {
  bool _isOn = false;
  double _targetTemperature = 20.0;
  double _currentTemperature = 18.0;

  Timer? _temperatureSimulationTimer;

  static const double minTemperature = 16.0;
  static const double maxTemperature = 30.0;
  static const double temperatureIncrement = 0.5;

  HvacDevice() {
    _startTemperatureSimulation();
  }

  bool get isOn => _isOn;
  double get targetTemperature => _targetTemperature;
  double get currentTemperature => _currentTemperature;

  void togglePower() {
    _isOn = !_isOn;
    notifyListeners();
  }

  void setPower(bool value) {
    if (_isOn != value) {
      _isOn = value;
      notifyListeners();
    }
  }

  void setTemperature(double temp) {
    final clampedTemp = temp.clamp(minTemperature, maxTemperature);
    final roundedTemp =
        (clampedTemp / temperatureIncrement).round() * temperatureIncrement;

    if (_targetTemperature != roundedTemp) {
      _targetTemperature = roundedTemp;
      notifyListeners();
    }
  }

  void adjustTemperature(double delta) {
    setTemperature(_targetTemperature + delta);
  }

  void increaseTemperature() {
    adjustTemperature(temperatureIncrement);
  }

  void decreaseTemperature() {
    adjustTemperature(-temperatureIncrement);
  }

  void _startTemperatureSimulation() {
    _temperatureSimulationTimer = Timer.periodic(const Duration(seconds: 2), (
      _,
    ) {
      if (_isOn) {
        if (_currentTemperature < _targetTemperature) {
          _currentTemperature = (_currentTemperature + 0.3).clamp(
            minTemperature,
            _targetTemperature,
          );
        } else if (_currentTemperature > _targetTemperature) {
          _currentTemperature = (_currentTemperature - 0.3).clamp(
            _targetTemperature,
            maxTemperature,
          );
        }
      } else {
        if (_currentTemperature > 18.0) {
          _currentTemperature = (_currentTemperature - 0.2).clamp(
            18.0,
            maxTemperature,
          );
        }
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _temperatureSimulationTimer?.cancel();
    super.dispose();
  }

  void updateFromCar(bool isOn, double targetTemp, double currentTemp) {
    _isOn = isOn;
    _targetTemperature = targetTemp;
    _currentTemperature = currentTemp;
    notifyListeners();
  }

  Map<String, dynamic> toMap() {
    return {
      'isOn': _isOn,
      'targetTemperature': _targetTemperature,
      'currentTemperature': _currentTemperature,
    };
  }
}
