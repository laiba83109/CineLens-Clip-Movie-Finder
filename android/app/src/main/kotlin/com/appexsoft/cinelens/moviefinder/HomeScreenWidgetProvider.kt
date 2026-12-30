package com.appexsoft.cinelens.moviefinder

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import com.appexsoft.cinelens.moviefinder.R
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File
import java.util.concurrent.Executors

class HomeScreenWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val appContext = context.applicationContext
        val imageName = widgetData.getString("filename", null)
        val pendingResult = goAsync()

        executor.execute {
            try {
                val bitmap = decodeSampledBitmap(imageName, maxSizePx = 512)
                for (appWidgetId in appWidgetIds) {
                    val views = RemoteViews(appContext.packageName, R.layout.home_screen_widget).apply {
                        if (bitmap != null) {
                            setImageViewBitmap(R.id.widget_image, bitmap)
                        }
                        val intent = appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)
                        if (intent != null) {
                            intent.putExtra("launched_from_widget", true)
                            val pendingIntent = PendingIntent.getActivity(
                                appContext,
                                0,
                                intent,
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                            )
                            setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                        }
                    }
                    appWidgetManager.updateAppWidget(appWidgetId, views)
                }
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                pendingResult?.finish()
            }
        }
    }

    private fun decodeSampledBitmap(path: String?, maxSizePx: Int): Bitmap? {
        if (path.isNullOrBlank()) return null
        val file = File(path)
        if (!file.exists()) return null

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.absolutePath, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        var sampleSize = 1
        while (bounds.outWidth / sampleSize > maxSizePx || bounds.outHeight / sampleSize > maxSizePx) {
            sampleSize *= 2
        }
        val opts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        return BitmapFactory.decodeFile(file.absolutePath, opts)
    }

    companion object {
        private val executor = Executors.newSingleThreadExecutor()
    }
}
