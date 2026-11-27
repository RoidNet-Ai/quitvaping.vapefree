package com.roidnet.quitvaping.vapefree

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.text.NumberFormat
import java.util.Locale

/**
 * Home-screen widget: days vape free and money saved. The app writes the quit
 * time, weekly spend and labels to shared preferences (home_widget plugin);
 * the numbers are computed here so they stay right between app launches.
 */
class QuitWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val quitAt = prefs.getString("quitAtMs", null)?.toLongOrNull()
        val weekly = prefs.getString("weeklyCost", null)?.toDoubleOrNull() ?: 0.0
        val symbol = prefs.getString("symbol", "") ?: ""
        val prefix = prefs.getString("symbolPrefix", "1") == "1"
        val lblDay = prefs.getString("lblDay", "day vape free") ?: ""
        val lblDays = prefs.getString("lblDays", "days vape free") ?: ""
        val lblSaved = prefs.getString("lblSaved", "Money saved") ?: ""
        val lblSetup = prefs.getString("lblSetup", "Open the app to set up") ?: ""
        val lang = prefs.getString("lang", "en") ?: "en"

        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        for (id in ids) {
            val v = RemoteViews(context.packageName, R.layout.widget_quit)
            if (quitAt == null) {
                v.setTextViewText(R.id.w_days, "-")
                v.setTextViewText(R.id.w_label, lblSetup)
                v.setTextViewText(R.id.w_saved, "")
            } else {
                val elapsed = (System.currentTimeMillis() - quitAt).coerceAtLeast(0)
                val days = elapsed / 86_400_000L
                val saved = weekly * (elapsed / 86_400_000.0) / 7.0
                val n = NumberFormat.getNumberInstance(Locale(lang)).apply {
                    maximumFractionDigits = if (saved >= 100) 0 else 2
                    minimumFractionDigits = maximumFractionDigits
                }.format(saved)
                val money = if (prefix) "$symbol$n" else "$n $symbol"
                v.setTextViewText(R.id.w_days, days.toString())
                v.setTextViewText(R.id.w_label, if (days == 1L) lblDay else lblDays)
                v.setTextViewText(R.id.w_saved, "$lblSaved: $money")
            }
            v.setOnClickPendingIntent(R.id.w_root, open)
            manager.updateAppWidget(id, v)
        }
    }
}
