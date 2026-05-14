package com.example.remx

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Interval alarms are rescheduled by android_alarm_manager_plus RebootBroadcastReceiver.
        // Daily/weekly notifications are rescheduled by flutter_local_notifications.
    }
}
