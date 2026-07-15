package com.del.delivery

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.del.delivery.ui.navigation.AppNavHost
import com.del.delivery.ui.theme.DeliveryTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        val container = (application as DeliveryApp).container
        setContent {
            DeliveryTheme {
                AppNavHost(
                    container = container,
                    sessionManager = container.sessionManager
                )
            }
        }
    }
}
