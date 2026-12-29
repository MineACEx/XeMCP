package org.xemcp.offline

import android.app.*
import android.content.*
import android.media.AudioManager
import android.net.*
import android.os.*
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val activity get() = this
    private val manager get() = getSystemService(NotificationManager::class.java)
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val prefs = getSharedPreferences("local", MODE_PRIVATE)
        MethodChannel(engine.dartExecutor.binaryMessenger, "xemcp/local").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "get" -> result.success(prefs.getString(call.arguments as String, null))
                    "put" -> {
                        prefs.edit().putString(call.argument<String>("key")!!, call.argument<String>("value")).apply()
                        result.success(null)
                    }
                    "snapshot" -> {
                        val data = deviceInfo().toMutableMap<String, Any?>()
                        data.putAll(health())
                        for (name in listOf("memory","storage","display","audio","power","network","clock")) {
                            runCatching { read("get_$name") }.getOrNull()?.let { data[name] = it }
                        }
                        data["notifications"] = manager.areNotificationsEnabled()
                        data["write"] = Settings.System.canWrite(this)
                        data["battery"] = getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)
                        result.success(data)
                    }
                    "settings" -> result.success(openSettings(call.arguments as String))
                    "notify" -> {
                        val channel = NotificationChannel("local","XeMCP Local", NotificationManager.IMPORTANCE_DEFAULT)
                        manager.createNotificationChannel(channel)
                        if (!manager.areNotificationsEnabled() || manager.getNotificationChannel("local").importance == NotificationManager.IMPORTANCE_NONE) {
                            result.success(false)
                        } else {
                            manager.notify(1, Notification.Builder(this, "local").setSmallIcon(R.drawable.ic_local)
                                .setContentTitle("XeMCP Local").setContentText(call.arguments as String).setAutoCancel(true).build())
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("local", e.javaClass.simpleName, null)
            }
        }
    }

    private fun openSettings(kind: String): Boolean {
        val uri = Uri.fromParts("package", packageName, null)
        val intents = when (kind) {
            "notifications" -> listOf(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE,packageName))
            "write" -> listOf(Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS,uri))
            "battery" -> listOf(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            "startup" -> listOf(
                Intent().setClassName("com.oplus.battery","com.oplus.startupapp.view.StartupAppListActivity"),
                Intent().setClassName("com.miui.securitycenter","com.miui.permcenter.autostart.AutoStartManagementActivity"),
                Intent().setClassName("com.coloros.safecenter","com.coloros.safecenter.permission.startup.StartupAppListActivity")
            )
            else -> emptyList()
        }
        for (intent in intents) if (runCatching { startActivity(intent) }.isSuccess) return true
        startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri))
        return false
    }

    private fun deviceInfo(): Map<String, Any> {
        val pkg = packageManager.getPackageInfo(packageName, 0)
        // A ported ROM may supply its donor phone's manufacturer and model.
        val k90 = Build.SKU == "annibale"
        return mapOf(
            "manufacturer" to if (k90) "REDMI" else Build.MANUFACTURER,
            "model" to if (k90) "K90" else Build.MODEL,
            "marketName" to if (k90) "REDMI K90" else Build.MODEL,
            "kernel" to android.system.Os.uname().release,
            "androidSdk" to Build.VERSION.SDK_INT,
            "androidRelease" to Build.VERSION.RELEASE,
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "packageName" to packageName,
            "versionName" to (pkg.versionName ?: ""),
        )
    }

    fun health(): Map<String,Any?> {
        val b = activity.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val temp = b?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -999)
        return mapOf("batteryPercent" to activity.getSystemService(BatteryManager::class.java).getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY),
            "charging" to activity.getSystemService(BatteryManager::class.java).isCharging,
            "batteryCelsius" to temp?.takeIf { it != -999 }?.div(10.0),
            "uptimeSeconds" to SystemClock.elapsedRealtime()/1000,
            "availableBytes" to StatFs(activity.filesDir.path).availableBytes)
    }
    private fun read(name:String):Map<String,Any?> {
        val power=getSystemService(PowerManager::class.java)
        val audio=getSystemService(AudioManager::class.java)
        val stream=AudioManager.STREAM_MUSIC
        return when(name) {
            "get_memory" -> {
                val info=ActivityManager.MemoryInfo()
                activity.getSystemService(ActivityManager::class.java).getMemoryInfo(info)
                mapOf("totalBytes" to info.totalMem,"availableBytes" to info.availMem,"lowMemory" to info.lowMemory)
            }
            "get_storage" -> {
                val st=StatFs(activity.filesDir.path)
                mapOf("totalBytes" to st.totalBytes,"availableBytes" to st.availableBytes)
            }
            "get_display" -> {
                val display=activity.display!!
                val mode=display.mode
                mapOf("width" to mode.physicalWidth,"height" to mode.physicalHeight,
                    "refreshHz" to display.refreshRate,"supportedHz" to display.supportedModes.map{it.refreshRate}.distinct(),
                    "densityDpi" to activity.resources.displayMetrics.densityDpi)
            }
            "get_power" -> mapOf("powerSave" to power.isPowerSaveMode,"thermalStatus" to power.currentThermalStatus,
                "idle" to power.isDeviceIdleMode,"interactive" to power.isInteractive)
            "get_network" -> {
                val cm=activity.getSystemService(ConnectivityManager::class.java)
                val caps=cm.getNetworkCapabilities(cm.activeNetwork)
                mapOf("validated" to (caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)==true),
                    "wifi" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)==true),
                    "cellular" to (caps?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)==true),
                    "metered" to cm.isActiveNetworkMetered)
            }
            "get_clock" -> mapOf("utcMillis" to System.currentTimeMillis(),"zone" to java.util.TimeZone.getDefault().id,
                "hour24" to android.text.format.DateFormat.is24HourFormat(activity))
            "get_audio" -> mapOf("music" to audio.getStreamVolume(stream),"maximum" to audio.getStreamMaxVolume(stream),
                "playing" to audio.isMusicActive,"ringerMode" to audio.ringerMode)
            else -> error("Unknown metric")
        }
    }
}
