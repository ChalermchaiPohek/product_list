package com.example.product_list

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val flavorChannel = "flavor"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Dart side of this channel lives in lib/flavor_channel.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, flavorChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // BuildConfig.FLAVOR is populated by the Gradle product
                    // flavor ("dev" / "prod").
                    "getFlavor" -> result.success(BuildConfig.FLAVOR)
                    else -> result.notImplemented()
                }
            }
    }
}
