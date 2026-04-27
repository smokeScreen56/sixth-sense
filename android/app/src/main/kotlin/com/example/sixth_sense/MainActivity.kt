package com.example.sixth_sense

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "sixth_sense/haptics"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "vibrate") {
                    val pattern = call.argument<List<Int>>("pattern")!!.map { it.toLong() }.toLongArray()
                    val amplitudes = call.argument<List<Int>>("amplitudes")!!.toIntArray()
                    val repeat = call.argument<Int>("repeat") ?: -1

                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                            val vibrator = vm.defaultVibrator
                            val effect = VibrationEffect.createWaveform(pattern, amplitudes, repeat)
                            vibrator.vibrate(effect)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            @Suppress("DEPRECATION")
                            val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
                            val effect = VibrationEffect.createWaveform(pattern, amplitudes, repeat)
                            vibrator.vibrate(effect)
                        } else {
                            @Suppress("DEPRECATION")
                            val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
                            @Suppress("DEPRECATION")
                            vibrator.vibrate(pattern, repeat)
                        }
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("VIBRATION_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}