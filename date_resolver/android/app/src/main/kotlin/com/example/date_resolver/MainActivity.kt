package com.example.date_resolver

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.MediaStore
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
            onOpenGallery = { openGalleryApp() },
        ).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger, intent)
        }
    }

    private fun openGalleryApp() {
        try {
            startActivity(
                Intent(Intent.ACTION_VIEW, MediaStore.Images.Media.EXTERNAL_CONTENT_URI)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        } catch (_: ActivityNotFoundException) {
            // No gallery/photos app on this phone: stay in Date Resolver.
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