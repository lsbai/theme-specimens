package local.themelab.theme_lab

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val preferences = getSharedPreferences("theme_specimens", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "local.themelab/settings")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(preferences.getString("theme", null))
                    "write" -> {
                        val value = call.arguments as? String
                        if (value == null) result.error("INVALID", "Expected settings JSON", null)
                        else {
                            preferences.edit().putString("theme", value).apply()
                            result.success(null)
                        }
                    }
                    "accent" -> result.success(
                        if (Build.VERSION.SDK_INT >= 31) getColor(android.R.color.system_accent1_500).toLong() and 0xffffffffL
                        else 0xFFD8C0C3L
                    )
                    else -> result.notImplemented()
                }
            }
    }
}
