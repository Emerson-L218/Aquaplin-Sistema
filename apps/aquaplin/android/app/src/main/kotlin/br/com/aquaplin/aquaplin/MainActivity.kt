package br.com.aquaplin.aquaplin

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Atualização do app: a versão nova vem do PC do escritório e o
        // Android mostra a tela de instalação (os dados continuam).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "br.com.aquaplin/atualizacao")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pasta" -> {
                        val pasta = File(filesDir, "atualizacoes")
                        pasta.mkdirs()
                        result.success(pasta.absolutePath)
                    }
                    "instalar" -> {
                        try {
                            result.success(instalar(call.argument<String>("caminho")!!))
                        } catch (e: Exception) {
                            result.error("falha", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** "permissao" se o Android ainda não deixa este app instalar atualizações. */
    private fun instalar(caminho: String): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ),
            )
            return "permissao"
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.atualizacao", File(caminho))
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
        return "ok"
    }
}
