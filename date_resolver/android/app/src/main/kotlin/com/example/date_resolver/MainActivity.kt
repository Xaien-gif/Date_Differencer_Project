package com.example.date_resolver

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var bridgeHandler: BridgeChannelHandler? = null
    private var thumbnailHandler: ThumbnailChannelHandler? = null
    private var folderHandler: FolderPickerChannel? = null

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
        // V3.2: separate thumbnail channel; frozen bridge handler untouched.
        thumbnailHandler?.dispose()
        thumbnailHandler = ThumbnailChannelHandler(applicationContext).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
        // V3.3: separate folder picker channel; frozen bridge untouched.
        folderHandler?.dispose()
        folderHandler = FolderPickerChannel(this, applicationContext).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (folderHandler?.onActivityResult(requestCode, resultCode, data) != true) {
            super.onActivityResult(requestCode, resultCode, data)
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
        thumbnailHandler?.dispose()
        thumbnailHandler = null
        folderHandler?.dispose()
        folderHandler = null
        super.onDestroy()
    }
}