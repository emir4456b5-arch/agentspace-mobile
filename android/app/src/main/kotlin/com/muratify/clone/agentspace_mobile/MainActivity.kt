package com.muratify.clone.agentspace_mobile

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.muratify.agentspace/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveState" -> {
                        try {
                            val data = call.argument<String>("data") ?: "{}"
                            val file = File(filesDir, "agentspace_state.json")
                            file.writeText(data, Charsets.UTF_8)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SAVE_ERROR", e.message, null)
                        }
                    }
                    "loadState" -> {
                        try {
                            val file = File(filesDir, "agentspace_state.json")
                            if (file.exists()) {
                                result.success(file.readText(Charsets.UTF_8))
                            } else {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("LOAD_ERROR", e.message, null)
                        }
                    }
                    "saveWorkspaceFile" -> {
                        try {
                            val path = call.argument<String>("path") ?: "output.txt"
                            val content = call.argument<String>("content") ?: ""
                            val safeRel = path.replace("..", "").trimStart('/')
                            val workspaceDir = File(filesDir, "workspace")
                            val target = File(workspaceDir, safeRel)
                            target.parentFile?.mkdirs()
                            target.writeText(content, Charsets.UTF_8)
                            result.success(target.absolutePath)
                        } catch (e: Exception) {
                            result.error("FILE_ERROR", e.message, null)
                        }
                    }
                    "shareText" -> {
                        try {
                            val title = call.argument<String>("title") ?: "AgentSpace Çıktısı"
                            val text = call.argument<String>("text") ?: ""
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, title)
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            startActivity(Intent.createChooser(intent, title))
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
