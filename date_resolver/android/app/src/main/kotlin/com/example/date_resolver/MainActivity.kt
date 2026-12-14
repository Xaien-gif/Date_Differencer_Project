package com.example.date_resolver

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var bridgeHandler: BridgeChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bridgeHandler?.dispose()
        bridgeHandler = BridgeChannelHandler(
            applicationContext,
            onExitToHome = { moveTaskToBack(true) },
        ).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger, intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        bridgeHandler?.handleIntent(intent, notifyFlutter = true)
    }

    override fun onDestroy() {
        bridgeHandler?.dispose()
        bridgeHandler = null
        super.onDestroy()
    }
}