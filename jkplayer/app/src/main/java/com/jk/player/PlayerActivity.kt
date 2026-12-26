package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.app.PictureInPictureParams
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.Toast
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.datasource.DataSource
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.datasource.ResolvingDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.ui.PlayerView

class PlayerActivity : GuardedActivity() {
    private lateinit var view: PlayerView
    private var player: ExoPlayer? = null
    private var index = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val channels = ChannelsActivity.playing
        if (channels.isEmpty()) return finish()
        index = savedInstanceState?.getInt("index") ?: intent.getIntExtra("index", 0)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_FULLSCREEN or
            View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
        view = PlayerView(this)
        view.setShowNextButton(true)
        view.setShowPreviousButton(true)
        val tracksBtn = Ui.pill(this, "Audio/Subtitle", outline = true).apply {
            setOnClickListener { showTrackPicker() }
        }
        setContentView(FrameLayout(this).apply {
            addView(view, FrameLayout.LayoutParams(-1, -1))
            addView(tracksBtn, FrameLayout.LayoutParams(-2, -2, android.view.Gravity.TOP or android.view.Gravity.END).apply {
                topMargin = Ui.dp(this@PlayerActivity, 20); rightMargin = Ui.dp(this@PlayerActivity, 20)
            })
        })
    }

    override fun onBlocked() = stopPlayer()

    override fun onAllowed() = startPlayer()

    override fun onStart() {
        super.onStart()
        startPlayer()
    }

    private fun remember(url: String) {
        val prefs = getSharedPreferences("channels", MODE_PRIVATE)
        val old = (prefs.getString("recent", "") ?: "").split("\n").filter { it.isNotEmpty() && it != url }
        prefs.edit().putString("recent", (listOf(url) + old).take(20).joinToString("\n")).apply()
    }

    private fun startPlayer() {
        if (player != null || blocked()) return
        val channels = ChannelsActivity.playing
        if (channels.isEmpty()) return
        // Ghana free/public CDN stream pota na domain nu Referer check kare che (hotlink protection).
        // Settings ma custom Referer na hoy to, har stream na pota na j domain ne Referer tarike mokalay chhe.
        val base = DefaultHttpDataSource.Factory().setAllowCrossProtocolRedirects(true).setUserAgent(Net.userAgent(this))
        val http: DataSource.Factory = ResolvingDataSource.Factory(base) { spec ->
            val ref = Net.referer(this) ?: "${spec.uri.scheme}://${spec.uri.host}/"
            spec.withAdditionalHeaders(mapOf("Referer" to ref))
        }
        val p = ExoPlayer.Builder(this)
            .setMediaSourceFactory(DefaultMediaSourceFactory(this).setDataSourceFactory(http))
            .build()
        p.setMediaItems(channels.map { MediaItem.fromUri(it.url) }, index, 0L)
        p.addListener(object : Player.Listener {
            override fun onPlayerError(error: PlaybackException) {
                Toast.makeText(this@PlayerActivity, "Aa channel chalu nathi", Toast.LENGTH_SHORT).show()
            }
            override fun onMediaItemTransition(item: MediaItem?, reason: Int) {
                index = p.currentMediaItemIndex
                remember(channels[index].url)
                p.prepare()
            }
        })
        remember(channels[index].url)
        p.prepare()
        p.play()
        view.player = p
        player = p
    }

    private fun showTrackPicker() {
        val p = player ?: return
        val tracks = p.currentTracks
        val labels = mutableListOf<String>()
        val actions = mutableListOf<() -> Unit>()
        labels.add("Subtitle: Band karo")
        actions.add { p.trackSelectionParameters = p.trackSelectionParameters.buildUpon().setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true).build() }
        for (group in tracks.groups) {
            val type = group.type
            if (type != C.TRACK_TYPE_AUDIO && type != C.TRACK_TYPE_TEXT) continue
            for (i in 0 until group.length) {
                val f = group.getTrackFormat(i)
                val lang = f.language ?: "?"
                val kind = if (type == C.TRACK_TYPE_AUDIO) "Audio" else "Subtitle"
                labels.add("$kind: ${f.label ?: lang} ($lang)")
                actions.add {
                    p.trackSelectionParameters = p.trackSelectionParameters.buildUpon()
                        .setTrackTypeDisabled(type, false)
                        .setOverrideForType(TrackSelectionOverride(group.mediaTrackGroup, i))
                        .build()
                }
            }
        }
        if (labels.size == 1) { Toast.makeText(this, "Koi extra audio/subtitle track nathi", Toast.LENGTH_SHORT).show(); return }
        AlertDialog.Builder(this).setTitle("Audio / Subtitle").setItems(labels.toTypedArray()) { _, which -> actions[which]() }.show()
    }

    private fun stopPlayer() {
        player?.let { index = it.currentMediaItemIndex; it.release() }
        player = null
    }

    override fun onStop() {
        stopPlayer()
        super.onStop()
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && player?.isPlaying == true) {
            runCatching { enterPictureInPictureMode(PictureInPictureParams.Builder().build()) }
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putInt("index", index)
        super.onSaveInstanceState(outState)
    }
}
