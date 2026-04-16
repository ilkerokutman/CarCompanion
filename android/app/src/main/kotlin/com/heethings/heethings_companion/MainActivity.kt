package com.heethings.heethings_companion

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "heethings.companion/car"
    private var methodChannel: MethodChannel? = null
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        HvacStateManager.setMethodChannel(methodChannel!!)
        
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "syncStatus" -> {
                    val isOn = call.argument<Boolean>("isOn") ?: false
                    val targetTemp = call.argument<Double>("targetTemperature") ?: 20.0
                    val currentTemp = call.argument<Double>("currentTemperature") ?: 18.0
                    
                    Log.d("CarBridge", "Status synced - On: $isOn, Target: $targetTemp°C, Current: $currentTemp°C")
                    
                    HvacStateManager.updateFromFlutter(isOn, targetTemp, currentTemp)
                    
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    override fun onDestroy() {
        methodChannel?.setMethodCallHandler(null)
        super.onDestroy()
    }
}
