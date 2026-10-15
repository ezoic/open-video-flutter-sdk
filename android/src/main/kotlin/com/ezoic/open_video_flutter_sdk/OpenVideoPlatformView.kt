package com.ezoic.open_video_flutter_sdk

import android.content.Context
import android.view.View
import android.view.ViewGroup
import com.ezoic.openvideo.OpenVideoPlayerListener
import com.ezoic.openvideo.OpenVideoPlayerView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class OpenVideoViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val map = args as? Map<*, *>
        val videoId = map?.get("videoId") as? String
        val playlistId = map?.get("playlistId") as? String
        return OpenVideoPlatformView(context, messenger, viewId, videoId, playlistId)
    }
}

class OpenVideoPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    videoId: String?,
    playlistId: String?,
) : PlatformView, OpenVideoPlayerListener, EventChannel.StreamHandler {
    private val player: OpenVideoPlayerView? =
        when {
            !videoId.isNullOrEmpty() -> OpenVideoPlayerView.forVideo(context, videoId)
            !playlistId.isNullOrEmpty() -> OpenVideoPlayerView.forPlaylist(context, playlistId)
            else -> null
        }
    private val box = player ?: android.view.View(context).apply { setBackgroundColor(0xFF000000.toInt()) }
    private val events = EventChannel(messenger, "com.ezoic/open_video_flutter_sdk/events/$viewId")
    private var sink: EventChannel.EventSink? = null

    init {
        player?.listener = this
        events.setStreamHandler(this)
    }

    override fun getView(): View = box

    override fun dispose() {
        events.setStreamHandler(null)
        sink = null
        player?.listener = null
        (player?.parent as? ViewGroup)?.removeView(player)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onContentStarted(player: OpenVideoPlayerView) {
        sink?.success(mapOf("event" to "contentStarted"))
    }

    override fun onFailed(player: OpenVideoPlayerView, error: Exception) {
        sink?.success(mapOf("event" to "failed", "message" to (error.message ?: "failed")))
    }

    override fun onPreviewLimit(player: OpenVideoPlayerView, watchUrl: String) {
        sink?.success(mapOf("event" to "previewLimit", "url" to watchUrl))
    }
}
