package com.example.ping_thing


import android.app.AppOpsManager
import android.app.usage.NetworkStatsManager
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.ping_thing/network_stats"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getNetworkStats" -> {
                    if (hasUsageStatsPermission()) {
                        try {
                            val stats = getNetworkStats()
                            result.success(stats)
                        } catch (e: Exception) {
                            result.error("ERROR", "Failed to get network stats: ${e.message}", null)
                        }
                    } else {
                        result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                    }
                }
                "hasPermission" -> {
                    result.success(hasUsageStatsPermission())
                }
                "requestPermission" -> {
                    openUsageAccessSettings()
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun getNetworkStats(): Map<String, Long> {
        val statsManager = getSystemService(Context.NETWORK_STATS_SERVICE) as NetworkStatsManager
        val packageName = applicationContext.packageName
        val uid = applicationContext.applicationInfo.uid
        
        // Get data for the last 30 days
        val endTime = System.currentTimeMillis()
        val startTime = endTime - (30L * 24 * 60 * 60 * 1000) // 30 days ago
        
        var mobileRx = 0L
        var mobileTx = 0L
        var wifiRx = 0L
        var wifiTx = 0L
        
        try {
            // Get mobile data stats
            val mobileBucket = statsManager.querySummaryForDevice(
                ConnectivityManager.TYPE_MOBILE,
                null,
                startTime,
                endTime
            )
            if (mobileBucket != null) {
                mobileRx = mobileBucket.rxBytes
                mobileTx = mobileBucket.txBytes
            }
        } catch (e: Exception) {
            // Mobile stats might not be available
            e.printStackTrace()
        }
        
        try {
            // Get WiFi data stats
            val wifiBucket = statsManager.querySummaryForDevice(
                ConnectivityManager.TYPE_WIFI,
                null,
                startTime,
                endTime
            )
            if (wifiBucket != null) {
                wifiRx = wifiBucket.rxBytes
                wifiTx = wifiBucket.txBytes
            }
        } catch (e: Exception) {
            // WiFi stats might not be available
            e.printStackTrace()
        }
        
        return mapOf(
            "mobileRx" to mobileRx,
            "mobileTx" to mobileTx,
            "wifiRx" to wifiRx,
            "wifiTx" to wifiTx
        )
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        startActivity(intent)
    }
}
