package com.jk.player

import android.app.Activity
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import android.widget.Toast
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.datasource.DefaultHttpDataSource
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
        setContentView(view)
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
        val http = DefaultHttpDataSource.Factory().setAllowCrossProtocolRedirects(true).setUserAgent(UA)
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

    private fun stopPlayer() {
        player?.let { index = it.currentMediaItemIndex; it.release() }
        player = null
    }

    override fun onStop() {
        stopPlayer()
        super.onStop()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putInt("index", index)
        super.onSaveInstanceState(outState)
    }
}
