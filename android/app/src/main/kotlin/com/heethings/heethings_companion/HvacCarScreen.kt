package com.heethings.heethings_companion

import android.R
import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.CarColor
import androidx.car.app.model.CarIcon
import androidx.car.app.model.GridItem
import androidx.car.app.model.GridTemplate
import androidx.car.app.model.ItemList
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.car.app.model.Toggle
import androidx.core.graphics.drawable.IconCompat

class HvacCarScreen(carContext: CarContext) : Screen(carContext) {
    
    init {
        HvacStateManager.setStateChangeListener {
            invalidate()
        }
    }

    override fun onGetTemplate(): Template {
        val paneBuilder = Pane.Builder()
        
        val isOn = HvacStateManager.isOn
        val targetTemperature = HvacStateManager.targetTemperature
        val currentTemperature = HvacStateManager.currentTemperature
        
        // Status row
        paneBuilder.addRow(
            Row.Builder()
                .setTitle("Heater A")
                .addText(if (isOn) "ON - Current: ${currentTemperature}°C" else "OFF - Current: ${currentTemperature}°C")
                .setToggle(
                    Toggle.Builder { checked ->
                        HvacStateManager.isOn = checked
                    }.setChecked(isOn).build()
                )
                .build()
        )
        
        if (isOn) {
            // Temperature display row
            paneBuilder.addRow(
                Row.Builder()
                    .setTitle("Set Temperature")
                    .addText("${targetTemperature}°C (16-30°C)")
                    .build()
            )
        }
        
        // Actions for temperature control
        if (isOn) {
            paneBuilder.addAction(
                Action.Builder()
                    .setTitle("- Lower")
                    .setOnClickListener {
                        if (targetTemperature > 16) {
                            HvacStateManager.targetTemperature = targetTemperature - 1
                        }
                    }
                    .build()
            )
            
            paneBuilder.addAction(
                Action.Builder()
                    .setTitle("+ Higher")
                    .setOnClickListener {
                        if (targetTemperature < 30) {
                            HvacStateManager.targetTemperature = targetTemperature + 1
                        }
                    }
                    .build()
            )
        }
        
        return PaneTemplate.Builder(paneBuilder.build())
            .setTitle("Heater A")
            .setHeaderAction(Action.APP_ICON)
            .build()
    }
}
