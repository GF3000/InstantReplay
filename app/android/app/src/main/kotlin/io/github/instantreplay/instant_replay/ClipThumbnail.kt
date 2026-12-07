package io.github.instantreplay.instant_replay

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import java.io.File
import java.util.concurrent.Executors

/**
 * Grabs one frame of a clip as a small JPEG, for the clip list and the library. A replay clip
 * ends just after the play (the Viewer saves what already happened), so the frame comes from
 * near the end rather than the first second.
 */
object ClipThumbnail {
    const val CHANNEL = "instant_replay/thumbnail"
    const val TAG = "ClipThumbnail"

    /** Its own thread, so thumbnails never wait behind an export. */
    val executor = Executors.newSingleThreadExecutor()

    /** How far before the end the frame is taken. */
    private const val BEFORE_END_US = 1_500_000L

    /** Writes the frame to [output] (written aside first, then renamed). */
    fun grab(input: String, output: String, width: Int) {
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(input)
            val durationUs = (retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: 0L) * 1000
            val atUs = (durationUs - BEFORE_END_US).coerceAtLeast(durationUs / 2).coerceAtLeast(0)
            val srcW = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull() ?: 0
            val srcH = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull() ?: 0
            val rotation = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)?.toIntOrNull() ?: 0
            val (w, h) = if (rotation % 180 == 0) srcW to srcH else srcH to srcW
            val height = if (w > 0 && h > 0) (width.toLong() * h / w).toInt() else width * 9 / 16
            val frame: Bitmap = retriever.getScaledFrameAtTime(
                atUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, width, height,
            ) ?: throw IllegalStateException("No frame in $input")
            val part = File("$output.part")
            try {
                part.outputStream().use { frame.compress(Bitmap.CompressFormat.JPEG, 80, it) }
            } finally {
                frame.recycle()
            }
            if (!part.renameTo(File(output))) throw IllegalStateException("Cannot rename $part")
        } finally {
            retriever.release()
        }
    }
}
