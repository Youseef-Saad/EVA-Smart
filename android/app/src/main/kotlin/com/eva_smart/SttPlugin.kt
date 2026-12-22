package com.eva_smart

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class SttPlugin(private val context: Context) : RecognitionListener {

    companion object {
        const val METHOD_CHANNEL = "eva.smart/stt"
        const val EVENT_CHANNEL  = "eva.smart/stt_events"
    }

    private var speechRecognizer: SpeechRecognizer? = null
    private var eventSink: EventChannel.EventSink? = null

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startListening" -> {
                        val locale = call.argument<String>("locale")
                            ?: Locale.getDefault().toString()
                        startListening(locale)
                        result.success(null)
                    }
                    "stopListening" -> {
                        stopListening()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                    eventSink = sink
                }
                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    private fun startListening(locale: String) {
        // Always destroy the previous recognizer before creating a new one.
        // This guarantees a fresh instance with no stale state.
        speechRecognizer?.destroy()
        speechRecognizer = SpeechRecognizer.createSpeechRecognizer(context)
        speechRecognizer?.setRecognitionListener(this)

        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                     RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
        }
        speechRecognizer?.startListening(intent)
    }

    private fun stopListening() {
        // Only stop, do not destroy — destruction happens at the next startListening()
        // call so the recognizer is always recreated fresh.
        speechRecognizer?.stopListening()
    }

    // ─── RecognitionListener ─────────────────────────────────────────

    override fun onReadyForSpeech(params: Bundle?) {
        eventSink?.success(mapOf("type" to "ready"))
    }

    override fun onBeginningOfSpeech() {}
    override fun onRmsChanged(rmsdB: Float) {}
    override fun onBufferReceived(buffer: ByteArray?) {}
    override fun onEndOfSpeech() {}

    override fun onError(error: Int) {
        eventSink?.success(mapOf("type" to "error", "code" to error))
    }

    override fun onResults(results: Bundle?) {
        val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
        val text = matches?.firstOrNull() ?: ""
        eventSink?.success(mapOf("type" to "result", "text" to text))
    }

    override fun onPartialResults(partialResults: Bundle?) {
        // Partial results are not forwarded — only final results trigger a command.
    }

    override fun onEvent(eventType: Int, params: Bundle?) {}
}
