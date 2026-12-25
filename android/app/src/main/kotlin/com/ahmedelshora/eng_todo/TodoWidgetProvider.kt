package com.ahmedelshora.eng_todo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class TodoWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            val widgetData = HomeWidgetPlugin.getData(context)
            val title = widgetData.getString("widget_title", "إنجاز - مهامي اليوم") ?: "إنجاز - مهامي اليوم"
            val task1 = widgetData.getString("widget_task_1", "افتح التطبيق وأضف أول مهمة!") ?: "افتح التطبيق وأضف أول مهمة!"
            val task2 = widgetData.getString("widget_task_2", "") ?: ""

            val views = RemoteViews(context.packageName, R.layout.todo_widget_layout).apply {
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_task_1, "• $task1")
                if (task2.isNotBlank()) {
                    setViewVisibility(R.id.widget_task_2, View.VISIBLE)
                    setTextViewText(R.id.widget_task_2, "• $task2")
                } else {
                    setViewVisibility(R.id.widget_task_2, View.GONE)
                }

                val launchIntent = Intent(context, MainActivity::class.java)
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
