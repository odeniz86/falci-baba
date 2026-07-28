package com.falcibaba.falci_baba

import android.app.Application
import androidx.work.Configuration

/**
 * WorkManager'ı güvenli başlatır (google_mobile_ads / FCM).
 * Varsayılan WorkManagerInitializer bazı cihazlarda WorkDatabase
 * oluştururken çöküyor.
 */
class FalciBabaApplication : Application(), Configuration.Provider {
    override val workManagerConfiguration: Configuration
        get() = Configuration.Builder()
            .setMinimumLoggingLevel(android.util.Log.INFO)
            .build()
}
