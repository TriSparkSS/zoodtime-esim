package com.zoodesimnew

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.telephony.euicc.DownloadableSubscription
import android.telephony.euicc.EuiccManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.zoodesimnew/esim"
    private val downloadAction = "com.zoodesimnew.EUICC_DOWNLOAD"
    private val resolveRequest = 4101

    private var pendingResult: MethodChannel.Result? = null
    private var pendingCode: String? = null
    private var receiverRegistered = false

    private val downloadReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val result = pendingResult ?: return
            val retry = intent?.getBooleanExtra("retry", false) == true
            when (resultCode) {
                EuiccManager.EMBEDDED_SUBSCRIPTION_RESULT_OK -> {
                    pendingResult = null
                    pendingCode = null
                    result.success(true)
                }
                EuiccManager.EMBEDDED_SUBSCRIPTION_RESULT_RESOLVABLE_ERROR -> {
                    if (retry || Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
                        finishWithError(result, "cancelled", "eSIM install was cancelled")
                        return
                    }
                    try {
                        euiccManager()?.startResolutionActivity(
                            this@MainActivity,
                            resolveRequest,
                            intent,
                            callbackIntent(retry = true),
                        )
                    } catch (error: Exception) {
                        finishWithError(result, "failed", error.message ?: "Resolution failed")
                    }
                }
                else -> {
                    val detail = intent?.getIntExtra(
                        EuiccManager.EXTRA_EMBEDDED_SUBSCRIPTION_DETAILED_CODE,
                        0,
                    )
                    finishWithError(result, "failed", "Download failed ($resultCode/$detail)")
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstallDirectly" -> result.success(canInstallDirectly())
                    "install" -> {
                        val code = call.argument<String>("activationCode").orEmpty()
                        startInstall(code, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != resolveRequest) return
        val code = pendingCode
        val result = pendingResult
        if (code.isNullOrEmpty() || result == null) return
        if (resultCode != RESULT_OK) {
            finishWithError(result, "cancelled", "eSIM install was cancelled")
            return
        }
        download(code, retry = true)
    }

    override fun onDestroy() {
        if (receiverRegistered) {
            unregisterReceiver(downloadReceiver)
            receiverRegistered = false
        }
        super.onDestroy()
    }

    private fun canInstallDirectly(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return false
        val manager = euiccManager() ?: return false
        return manager.isEnabled
    }

    private fun startInstall(activationCode: String, result: MethodChannel.Result) {
        if (!canInstallDirectly()) {
            result.error("unavailable", "Direct eSIM install is not available", null)
            return
        }
        if (activationCode.isBlank()) {
            result.error("invalid", "Missing activation code", null)
            return
        }
        pendingResult = result
        pendingCode = activationCode
        ensureReceiver()
        download(activationCode, retry = false)
    }

    private fun download(activationCode: String, retry: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return
        try {
            val subscription = DownloadableSubscription.forActivationCode(activationCode)
            euiccManager()?.downloadSubscription(
                subscription,
                true,
                callbackIntent(retry),
            )
        } catch (error: Exception) {
            val result = pendingResult ?: return
            finishWithError(result, "failed", error.message ?: "Download failed")
        }
    }

    private fun callbackIntent(retry: Boolean): PendingIntent {
        val intent = Intent(downloadAction)
            .setPackage(packageName)
            .putExtra("retry", retry)
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        return PendingIntent.getBroadcast(this, if (retry) 1 else 0, intent, flags)
    }

    private fun ensureReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter(downloadAction)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(downloadReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(downloadReceiver, filter)
        }
        receiverRegistered = true
    }

    private fun euiccManager(): EuiccManager? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            getSystemService(EuiccManager::class.java)
        } else {
            null
        }
    }

    private fun finishWithError(
        result: MethodChannel.Result,
        code: String,
        message: String,
    ) {
        pendingResult = null
        pendingCode = null
        result.error(code, message, null)
    }
}
