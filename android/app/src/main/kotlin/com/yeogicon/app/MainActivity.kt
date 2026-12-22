package com.yeogicon.app

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 바코드 화면이 떠 있는 동안 최근 앱 화면에 사진이 남지 않게 한다 (lib/shared/widgets/privacy_cover.dart)
        // 안드로이드 13(API 33) 이상만 지원. 그 아래는 플러터 덮개만 쓴다. 화면 캡처는 막지 않는다.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "yeogicon/privacy").setMethodCallHandler { call, result ->
            when (call.method) {
                "setHiddenFromRecents" -> {
                    val hide = call.arguments as? Boolean ?: false
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        setRecentsScreenshotEnabled(!hide)
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        ImageReader.register(this, flutterEngine.dartExecutor.binaryMessenger)
    }
}
