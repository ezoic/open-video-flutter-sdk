package com.ezoic.open_video_flutter_sdk

import android.app.Application
import com.ezoic.openvideo.OpenVideo
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

class OpenVideoFlutterSdkPlugin :
    FlutterPlugin,
    MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var application: Application
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        application = binding.applicationContext as Application
        channel = MethodChannel(binding.binaryMessenger, "com.ezoic/open_video_flutter_sdk")
        channel.setMethodCallHandler(this)
        binding.platformViewRegistry.registerViewFactory(
            "com.ezoic/open_video_flutter_sdk/player",
            OpenVideoViewFactory(binding.binaryMessenger),
        )
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        if (call.method != "configure") {
            result.notImplemented()
            return
        }
        val domain = call.argument<String>("domain")
        if (domain.isNullOrBlank()) {
            result.error("configure", "domain is required", null)
            return
        }
        scope.launch {
            try {
                OpenVideo.configure(application, domain)
                // The engine may have detached while configure ran; its Result is then stale.
                if (isActive) result.success(null)
            } catch (error: Exception) {
                if (isActive) result.error("configure", error.message, null)
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }
}
