package cg.starbotia.sg_proprietaires

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val canal = NotificationChannel("high_importance_channel", "SG Propriétaires", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Versements, relevés et messages de l'agence"
                enableVibration(true)
            }
            getSystemService(NotificationManager::class.java).createNotificationChannel(canal)
        }
    }
}
