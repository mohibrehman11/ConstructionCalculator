package com.primebuild.constructioncalculator

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Currency
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.primebuild.constructioncalculator/actions"
        private val ioExecutor = Executors.newSingleThreadExecutor()
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val subject = call.argument<String>("subject") ?: "PrimeBuild"
                        val sendIntent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_SUBJECT, subject)
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        try {
                            startActivity(Intent.createChooser(sendIntent, "Share PrimeBuild"))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "openStore" -> {
                        val pkg = packageName
                        try {
                            val marketIntent = Intent(
                                Intent.ACTION_VIEW,
                                Uri.parse("market://details?id=$pkg")
                            )
                            startActivity(marketIntent)
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            try {
                                val webIntent = Intent(
                                    Intent.ACTION_VIEW,
                                    Uri.parse("https://play.google.com/store/apps/details?id=$pkg")
                                )
                                startActivity(webIntent)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        }
                    }

                    "openMoreApps" -> {
                        val developer = call.argument<String>("developer") ?: "Wishpool"
                        val webUrl = call.argument<String>("url")
                            ?: "https://play.google.com/store/apps/developer?id=${Uri.encode(developer)}"
                        try {
                            val marketIntent = Intent(
                                Intent.ACTION_VIEW,
                                Uri.parse("market://search?q=pub:${Uri.encode(developer)}")
                            )
                            startActivity(marketIntent)
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            try {
                                val webIntent = Intent(Intent.ACTION_VIEW, Uri.parse(webUrl))
                                startActivity(webIntent)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        }
                    }

                    "sendEmail" -> {
                        val to = call.argument<String>("to") ?: ""
                        val subject = call.argument<String>("subject") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        val uri = Uri.parse(
                            "mailto:${Uri.encode(to)}" +
                                "?subject=${Uri.encode(subject)}" +
                                "&body=${Uri.encode(body)}"
                        )
                        val emailIntent = Intent(Intent.ACTION_SENDTO, uri)
                        try {
                            startActivity(Intent.createChooser(emailIntent, "Send Feedback"))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "getDeviceRegion" -> {
                        try {
                            val tm = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
                            val simCountry = tm?.simCountryIso?.trim()?.uppercase(Locale.US) ?: ""
                            val netCountry = tm?.networkCountryIso?.trim()?.uppercase(Locale.US) ?: ""
                            val localeCountry = Locale.getDefault().country.trim().uppercase(Locale.US)
                            val tzId = TimeZone.getDefault().id

                            val chosenCountry = when {
                                simCountry.length == 2 -> simCountry
                                netCountry.length == 2 -> netCountry
                                localeCountry.length == 2 -> localeCountry
                                else -> ""
                            }

                            var currencyCode = ""
                            if (chosenCountry.length == 2) {
                                try {
                                    currencyCode = Currency.getInstance(Locale("", chosenCountry)).currencyCode
                                } catch (_: Exception) {
                                    currencyCode = ""
                                }
                            }

                            result.success(
                                mapOf(
                                    "simCountry" to simCountry,
                                    "networkCountry" to netCountry,
                                    "localeCountry" to localeCountry,
                                    "country" to chosenCountry,
                                    "currencyCode" to currencyCode,
                                    "timezone" to tzId
                                )
                            )
                        } catch (_: Exception) {
                            result.success(emptyMap<String, String>())
                        }
                    }

                    "readStorage" -> {
                        val appFilesDir = filesDir
                        ioExecutor.execute {
                            val data = try {
                                val file = File(appFilesDir, "primebuild_state.json")
                                if (file.exists()) file.readText(Charsets.UTF_8) else null
                            } catch (_: Exception) {
                                null
                            }
                            mainHandler.post { result.success(data) }
                        }
                    }

                    "writeStorage" -> {
                        val content = call.argument<String>("content") ?: ""
                        val appFilesDir = filesDir
                        ioExecutor.execute {
                            val ok = try {
                                val target = File(appFilesDir, "primebuild_state.json")
                                val tmp = File(appFilesDir, "primebuild_state.json.tmp")
                                tmp.writeText(content, Charsets.UTF_8)
                                if (!tmp.renameTo(target)) {
                                    target.writeText(content, Charsets.UTF_8)
                                    tmp.delete()
                                }
                                true
                            } catch (_: Exception) {
                                false
                            }
                            mainHandler.post { result.success(ok) }
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
