package com.example.learnova

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import java.net.CookieHandler
import java.net.CookieManager

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // تفعيل إدارة الكوكيز الافتراضية لجميع طلبات HTTP في التطبيق
        CookieHandler.setDefault(CookieManager())
    }
}