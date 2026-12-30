package com.appexsoft.cinelens.moviefinder

import android.app.Application
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.tiktok.TikTokBusinessSdk
import com.tiktok.TikTokBusinessSdk.LogLevel
import com.tiktok.appevents.base.EventName

class MovieFinderApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        // Defer TikTok past cold-start window focus and first frame to avoid
        // startup Binder / "No focused window" ANRs.
        Handler(Looper.getMainLooper()).postDelayed({
            initTikTokSdk()
        }, 2000L)
    }

    private fun initTikTokSdk() {
        try {
            val config = TikTokBusinessSdk.TTConfig(this, ACCESS_TOKEN)
                .setAppId(APP_ID)
                .setTTAppId(TT_APP_ID)
                .setLogLevel(LogLevel.NONE)

            TikTokBusinessSdk.initializeSdk(config, object : TikTokBusinessSdk.TTInitCallback {
                override fun success() {
                    TikTokBusinessSdk.trackTTEvent(EventName.LAUNCH_APP)
                }

                override fun fail(code: Int, msg: String?) {
                    Log.e(TAG, "TikTok SDK init failed: code=$code msg=$msg")
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "TikTok SDK init error", e)
        }
    }

    companion object {
        private const val TAG = "MovieFinderApplication"
        private const val APP_ID = "com.appexsoft.cinelens.moviefinder"
        private const val TT_APP_ID = "7664922697282650133"
        private const val ACCESS_TOKEN = "TTGpSvvsQuP5vzDriP5Co4Wk3vB6BsGp"
    }
}
