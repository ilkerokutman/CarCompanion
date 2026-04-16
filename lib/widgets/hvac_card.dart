import 'package:flutter/material.dart';
import '../models/hvac_device.dart';

class HvacCard extends StatelessWidget {
  final HvacDevice device;

  const HvacCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOn = device.isOn;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(32.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20.0,
            offset: const Offset(0, 10),
          ),
          if (isOn)
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
              blurRadius: 30.0,
              spreadRadius: 5.0,
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Heater A',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildPowerSwitch(context),
              ],
            ),
            const SizedBox(height: 40),
            _buildTemperatureDisplay(context),
            const SizedBox(height: 40),
            _buildTemperatureControls(context),
            const SizedBox(height: 24),
            _buildStatusIndicator(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPowerSwitch(BuildContext context) {
    final theme = Theme.of(context);
    return Switch(
      value: device.isOn,
      onChanged: (_) => device.togglePower(),
      activeTrackColor: theme.colorScheme.primary,
    );
  }

  Widget _buildTemperatureDisplay(BuildContext context) {
    final theme = Theme.of(context);
    final isOn = device.isOn;

    return Column(
      children: [
        Text(
          'Current Temperature',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: theme.textTheme.displayLarge!.copyWith(
            fontSize: 72,
            fontWeight: FontWeight.bold,
            color: isOn
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          child: Text('${device.currentTemperature.round()}°'),
        ),
      ],
    );
  }

  Widget _buildTemperatureControls(BuildContext context) {
    final theme = Theme.of(context);
    final isOn = device.isOn;

    if (!isOn) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          'Set Temperature',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildControlButton(
              context,
              icon: Icons.remove,
              onPressed: device.decreaseTemperature,
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${device.targetTemperature.round()}°C',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),

            _buildControlButton(
              context,
              icon: Icons.add,
              onPressed: device.increaseTemperature,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final theme = Theme.of(context);
    return Material(
      color: onPressed != null
          ? theme.colorScheme.primary
          : theme.colorScheme.onSurface.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 32,
            color: onPressed != null
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface.withValues(alpha: 0.38),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final isOn = device.isOn;
    final isHeating =
        isOn && device.currentTemperature < device.targetTemperature;
    final isCooling =
        isOn && device.currentTemperature > device.targetTemperature;

    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (!isOn) {
      statusText = 'OFF';
      statusColor = theme.colorScheme.onSurface.withValues(alpha: 0.4);
      statusIcon = Icons.power_settings_new;
    } else if (isHeating) {
      statusText = 'HEATING';
      statusColor = Colors.orange;
      statusIcon = Icons.whatshot;
    } else if (isCooling) {
      statusText = 'COOLING';
      statusColor = Colors.blue;
      statusIcon = Icons.ac_unit;
    } else {
      statusText = 'MAINTAINING';
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 8),
          Text(
            statusText,
            style: theme.textTheme.titleSmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
