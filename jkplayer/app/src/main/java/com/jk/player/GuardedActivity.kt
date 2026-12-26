package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import org.json.JSONObject
import java.io.File
import java.net.URL
import kotlin.concurrent.thread

private const val LIST = "https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/apps.json"
private const val PAGE = "https://jaytailor9395.github.io/JK-Store/?a="

/** Har screen par: JK Store se install, naya version, root, VPN, fakt mobile data. */
open class GuardedActivity : Activity() {
    companion object {
        @Volatile private var newest = 0L
        @Volatile private var asked = false
    }

    private var dialog: AlertDialog? = null
    private var callback: ConnectivityManager.NetworkCallback? = null
    private var caps: NetworkCapabilities? = null
    private var started = false

    open fun onBlocked() {}
    open fun onAllowed() {}

    private val debug get() = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0

    override fun onStart() {
        super.onStart()
        started = true
        val cm = getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
        caps = cm.getNetworkCapabilities(cm.activeNetwork)
        callback = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, c: NetworkCapabilities) = runOnUiThread { caps = c; check() }
            override fun onLost(network: Network) = runOnUiThread { caps = null; check() }
        }.also { cm.registerDefaultNetworkCallback(it) }
        check()
        checkUpdate()
    }

    override fun onStop() {
        started = false
        callback?.let { (getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager).unregisterNetworkCallback(it) }
        callback = null
        dialog?.dismiss()
        dialog = null
        super.onStop()
    }

    private fun reason(): Pair<String, Boolean>? { // message, JK Store button
        if (!debug) {
            val from = runCatching {
                if (Build.VERSION.SDK_INT >= 30) packageManager.getInstallSourceInfo(packageName).installingPackageName
                else @Suppress("DEPRECATION") packageManager.getInstallerPackageName(packageName)
            }.getOrNull()
            if (from != "com.jk.store") return "Aa app JK Store thi install karo." to true
            if (listOf("/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su").any { File(it).exists() })
                return "Root phone par aa app nathi chalti." to false
        }
        if (newest > version()) return "Update jaruri che. JK Store thi update karo." to true
        val c = caps ?: return "Mobile data chalu karo." to false
        if (c.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) return "VPN bandh karo." to false
        if (!c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) return "Aa app fakt mobile data par chale che. WiFi bandh karo." to false
        return null
    }

    private var shown: String? = null

    private fun check() {
        if (!started || isFinishing) return
        val r = reason()
        if (r != null && dialog != null && shown == r.first) return
        val was = dialog != null
        dialog?.dismiss()
        dialog = null
        if (r == null) { if (was) onAllowed(); return }
        onBlocked()
        shown = r.first
        val b = AlertDialog.Builder(this).setTitle("JK Player").setMessage(r.first).setCancelable(false)
            .setNegativeButton("Bandh karo") { _, _ -> finishAffinity() }
        if (r.second) b.setPositiveButton("JK Store kholo") { _, _ ->
            runCatching { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("jkstore://app?id=$packageName"))) }
                .onFailure { runCatching { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(PAGE + packageName))) } }
            finishAffinity()
        }
        dialog = b.show()
    }

    fun blocked() = reason() != null

    @Suppress("DEPRECATION")
    private fun version(): Long = packageManager.getPackageInfo(packageName, 0).versionCode.toLong()

    private fun checkUpdate() {
        if (asked) return
        asked = true
        thread {
            runCatching {
                val apps = JSONObject(URL(LIST).readText()).getJSONArray("apps")
                for (i in 0 until apps.length()) apps.getJSONObject(i).let {
                    if (it.getString("package") == packageName) newest = it.getLong("versionCode")
                }
            }.onFailure { asked = false }
            runOnUiThread { check() }
        }
    }
}
