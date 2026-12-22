package com.yeogicon.app

import android.content.Context
import android.graphics.Rect
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * 이미지에서 바코드와 글자를 읽는다. 구글 ML Kit을 휴대폰 안에서만 돌려 이미지가 밖으로 나가지 않는다.
 *
 * 아이폰의 ImageReader(AppDelegate.swift)와 같은 모양으로 돌려준다 (lib/features/gifticon/data/scan/image_reader.dart).
 * 자리(box)는 왼쪽 위를 0, 오른쪽 아래를 1로 본 [왼쪽, 위, 오른쪽, 아래]
 */
object ImageReader {
    private val worker = Executors.newSingleThreadExecutor()

    fun register(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        val main = Handler(Looper.getMainLooper())
        MethodChannel(messenger, "yeogicon/image_reader").setMethodCallHandler { call, result ->
            val path = call.argument<String>("path")
            if (call.method != "read" || path == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val withText = call.argument<Boolean>("text") ?: true
            worker.execute {
                val image = try {
                    InputImage.fromFilePath(app, Uri.fromFile(File(path)))
                } catch (e: Exception) {
                    main.post { result.error("open_failed", "이미지를 열 수 없음", null) }
                    return@execute
                }
                try {
                    val answer = mapOf("barcodes" to barcodes(image), "lines" to if (withText) lines(image) else emptyList())
                    main.post { result.success(answer) }
                } catch (e: Exception) {
                    main.post { result.error("read_failed", e.message, null) }
                }
            }
        }
    }

    private fun barcodes(image: InputImage): List<Map<String, Any>> =
        BarcodeScanning.getClient().use { scanner ->
            Tasks.await(scanner.process(image)).mapNotNull { found ->
                val value = found.rawValue
                val box = found.boundingBox
                if (value.isNullOrEmpty() || box == null) return@mapNotNull null
                mapOf("value" to value, "format" to nameOf(found.format), "box" to box.normalized(image))
            }
        }

    /** 글자를 못 읽어도 바코드는 돌려주게 빈 목록으로 넘긴다 */
    private fun lines(image: InputImage): List<Map<String, Any>> =
        try {
            TextRecognition.getClient(KoreanTextRecognizerOptions.Builder().build()).use { recognizer ->
                Tasks.await(recognizer.process(image)).textBlocks.flatMap { it.lines }.mapNotNull { line ->
                    val box = line.boundingBox ?: return@mapNotNull null
                    mapOf("text" to line.text, "box" to box.normalized(image))
                }
            }
        } catch (e: Exception) {
            emptyList()
        }

    private fun Rect.normalized(image: InputImage): List<Double> {
        val w = image.width.toDouble()
        val h = image.height.toDouble()
        return listOf(left / w, top / h, right / w, bottom / h)
    }

    private fun nameOf(format: Int): String = when (format) {
        Barcode.FORMAT_CODE_128 -> "code128"
        Barcode.FORMAT_EAN_13 -> "ean13"
        Barcode.FORMAT_EAN_8 -> "ean8"
        Barcode.FORMAT_UPC_A -> "upcA"
        Barcode.FORMAT_CODE_39 -> "code39"
        Barcode.FORMAT_ITF -> "itf"
        Barcode.FORMAT_QR_CODE -> "qr"
        Barcode.FORMAT_PDF417 -> "pdf417"
        Barcode.FORMAT_DATA_MATRIX -> "dataMatrix"
        else -> "unknown"
    }
}
