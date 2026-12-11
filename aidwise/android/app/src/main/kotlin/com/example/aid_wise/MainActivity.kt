package com.example.aid_wise

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var updater: AidWiseUpdater? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        updater = AidWiseUpdater(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onDestroy() {
        updater?.close()
        updater = null
        super.onDestroy()
    }
}
