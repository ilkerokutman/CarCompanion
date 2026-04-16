package com.heethings.heethings_companion

import io.flutter.plugin.common.MethodChannel

object HvacStateManager {
    var isOn: Boolean = false
        set(value) {
            field = value
            notifyFlutter()
        }
    
    var targetTemperature: Int = 20
        set(value) {
            field = value
            notifyFlutter()
        }
    
    var currentTemperature: Int = 18
        set(value) {
            field = value
            notifyFlutter()
        }
    
    private var methodChannel: MethodChannel? = null
    private var onStateChanged: (() -> Unit)? = null
    
    fun setMethodChannel(channel: MethodChannel) {
        methodChannel = channel
    }
    
    fun setStateChangeListener(listener: () -> Unit) {
        onStateChanged = listener
    }
    
    fun updateFromFlutter(isOn: Boolean, targetTemp: Double, currentTemp: Double) {
        this.isOn = isOn
        this.targetTemperature = targetTemp.toInt()
        this.currentTemperature = currentTemp.toInt()
        onStateChanged?.invoke()
    }
    
    private fun notifyFlutter() {
        methodChannel?.invokeMethod("updateState", mapOf(
            "isOn" to isOn,
            "targetTemperature" to targetTemperature.toDouble(),
            "currentTemperature" to currentTemperature.toDouble()
        ))
        onStateChanged?.invoke()
    }
}
