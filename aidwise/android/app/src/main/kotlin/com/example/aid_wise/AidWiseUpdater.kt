package com.example.aid_wise

import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.StatFs
import android.os.SystemClock
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URI
import java.security.MessageDigest
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.zip.ZipFile

class AidWiseUpdater(
    private val activity: MainActivity,
    messenger: BinaryMessenger
) {
    private val channel = MethodChannel(messenger, "aidwise/updates")
    private val executor = Executors.newSingleThreadExecutor()
    private val busy = AtomicBoolean(false)
    private val cancelled = AtomicBoolean(false)
    private val closed = AtomicBoolean(false)
    private val directory = File(activity.cacheDir, "aidwise_updates")
    private var verified: Verified? = null
    private val abis = setOf("armeabi-v7a", "arm64-v8a", "x86_64")

    private data class Verified(val file: File, val version: String, val architecture: String)
    private class UpdateError(val code: String) : Exception(code)

    init {
        directory.listFiles()?.filter {
            System.currentTimeMillis() - it.lastModified() > 24L * 60 * 60 * 1000
        }?.forEach { it.delete() }
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "architecture" -> result.success(installedArchitecture())
                    "canInstall" -> result.success(canInstall())
                    "openInstallSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            activity.startActivity(Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:${activity.packageName}")
                            ))
                        } else {
                            activity.startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
                        }
                        result.success(null)
                    }
                    "cancel" -> {
                        cancelled.set(true)
                        result.success(null)
                    }
                    "discard" -> {
                        if (busy.get()) throw UpdateError("busy")
                        verified?.file?.delete()
                        verified = null
                        result.success(null)
                    }
                    "download" -> {
                        val url = call.argument<String>("url") ?: throw UpdateError("invalid")
                        val name = call.argument<String>("name") ?: throw UpdateError("invalid")
                        val size = call.argument<Number>("size")?.toLong() ?: throw UpdateError("invalid")
                        val version = call.argument<String>("version") ?: throw UpdateError("invalid")
                        val digest = call.argument<String>("sha256")
                        val manifest = call.argument<String>("checksumsUrl")
                        if (!busy.compareAndSet(false, true)) throw UpdateError("busy")
                        cancelled.set(false)
                        verified = null
                        executor.execute {
                            try {
                                val candidate = download(url, name, size, version, digest, manifest)
                                if (closed.get() || cancelled.get()) {
                                    candidate.file.delete()
                                    throw UpdateError("cancelled")
                                }
                                activity.runOnUiThread {
                                    busy.set(false)
                                    if (closed.get() || cancelled.get()) {
                                        candidate.file.delete()
                                        result.error("cancelled", null, null)
                                    } else {
                                        verified = candidate
                                        result.success(null)
                                    }
                                }
                            } catch (e: Exception) {
                                activity.runOnUiThread {
                                    busy.set(false)
                                    result.error(
                                        if (cancelled.get()) "cancelled" else
                                            (e as? UpdateError)?.code ?: "download_failed",
                                        null, null
                                    )
                                }
                            }
                        }
                    }
                    "install" -> {
                        if (busy.get()) throw UpdateError("busy")
                        if (!canInstall()) throw UpdateError("permission")
                        val candidate = verified ?: throw UpdateError("not_ready")
                        if (!candidate.file.isFile) throw UpdateError("not_ready")
                        val uri = FileProvider.getUriForFile(
                            activity, "${activity.packageName}.updateprovider", candidate.file
                        )
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            clipData = ClipData.newRawUri("AidWise update", uri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        activity.startActivity(intent)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error((e as? UpdateError)?.code ?: "installer_failed", null, null)
            }
        }
    }

    private fun canInstall(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    private fun apkAbis(file: File): Set<String> {
        val found = mutableSetOf<String>()
        ZipFile(file).use { zip ->
            val entries = zip.entries()
            while (entries.hasMoreElements()) {
                val name = entries.nextElement().name
                val match = Regex("^lib/([^/]+)/libflutter\\.so$").matchEntire(name)
                if (match != null) found.add(match.groupValues[1])
            }
        }
        return found
    }

    private fun architecture(found: Set<String>): String {
        if (found.isEmpty() || !abis.containsAll(found)) return "unknown"
        if (found.size > 1) return "universal"
        return when (found.single()) {
            "armeabi-v7a" -> "arm32"
            "arm64-v8a" -> "arm64"
            "x86_64" -> "x64"
            else -> "unknown"
        }
    }

    private fun installedArchitecture(): String {
        return try {
            val info = activity.applicationInfo
            val paths = listOf(info.sourceDir) + (info.splitSourceDirs?.toList() ?: emptyList())
            architecture(paths.flatMap { apkAbis(File(it)) }.toSet())
        } catch (_: Exception) {
            "unknown"
        }
    }

    private fun checkCancelled() {
        if (closed.get() || cancelled.get() || Thread.currentThread().isInterrupted) {
            throw UpdateError("cancelled")
        }
    }

    private fun releaseUri(raw: String, name: String, version: String): URI {
        val uri = URI(raw)
        val prefix = "/Shiruuukawa/AidWise/releases/download/"
        if (uri.scheme != "https" || uri.host != "github.com" ||
            uri.userInfo != null || uri.port != -1 || uri.query != null ||
            uri.fragment != null || !uri.path.startsWith(prefix)
        ) throw UpdateError("invalid")
        val parts = uri.path.removePrefix(prefix).split('/')
        if (parts.size != 2 || parts[1] != name ||
            parts[0].removePrefix("v").removePrefix("V").substringBefore("+") != version
        ) throw UpdateError("invalid")
        return uri
    }

    private fun openDownload(initial: URI): HttpURLConnection {
        var uri = initial
        repeat(6) {
            checkCancelled()
            val host = uri.host
            if (uri.scheme != "https" || uri.userInfo != null ||
                (uri.port != -1 && uri.port != 443) ||
                host !in setOf("github.com", "release-assets.githubusercontent.com",
                    "objects.githubusercontent.com", "github-releases.githubusercontent.com")
            ) throw UpdateError("invalid")
            val connection = uri.toURL().openConnection() as HttpURLConnection
            connection.instanceFollowRedirects = false
            connection.connectTimeout = 15000
            connection.readTimeout = 15000
            connection.setRequestProperty("Accept-Encoding", "identity")
            connection.setRequestProperty("User-Agent", "AidWise-Android-Updater")
            try {
                val status = connection.responseCode
                if (status == 200) return connection
                if (status !in setOf(301, 302, 303, 307, 308)) {
                    throw UpdateError("download_failed")
                }
                val location = connection.getHeaderField("Location") ?: throw UpdateError("invalid")
                uri = uri.resolve(location)
            } catch (e: Exception) {
                connection.disconnect()
                throw e
            }
            connection.disconnect()
        }
        throw UpdateError("download_failed")
    }

    private fun sha256FromManifest(raw: String, name: String, version: String): String {
        val connection = openDownload(releaseUri(raw, "SHA256SUMS", version))
        try {
            val bytes = connection.inputStream.use { input ->
                val output = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(4096)
                while (true) {
                    checkCancelled()
                    val count = input.read(buffer)
                    if (count < 0) break
                    if (output.size() + count > 65536) throw UpdateError("checksum")
                    output.write(buffer, 0, count)
                }
                output.toByteArray()
            }
            val matches = bytes.toString(Charsets.UTF_8).lineSequence().mapNotNull { line ->
                val match = Regex("^([a-fA-F0-9]{64})\\s+\\*?(.+)$").matchEntire(line.trim())
                if (match != null && match.groupValues[2] == name) {
                    match.groupValues[1].lowercase()
                } else null
            }.toList()
            return matches.singleOrNull() ?: throw UpdateError("checksum")
        } finally {
            connection.disconnect()
        }
    }

    private fun download(
        url: String, name: String, size: Long, version: String,
        digest: String?, manifest: String?
    ): Verified {
        val currentArch = installedArchitecture()
        if (currentArch == "unknown") throw UpdateError("architecture")
        if (!Regex("^\\d+\\.\\d+\\.\\d+$").matches(version) ||
            !name.equals("AidWise-v$version-$currentArch.apk", ignoreCase = true) ||
            size <= 0L || size > 512L * 1024 * 1024
        ) throw UpdateError("invalid")
        val initial = releaseUri(url, name, version)
        if (!directory.exists() && !directory.mkdirs()) throw UpdateError("storage")
        directory.listFiles()?.forEach { it.delete() }
        if (StatFs(directory.path).availableBytes < size + 32L * 1024 * 1024) {
            throw UpdateError("storage")
        }
        val expected = digest?.lowercase()?.takeIf { Regex("^[a-f0-9]{64}$").matches(it) }
            ?: manifest?.let { sha256FromManifest(it, name, version) }
            ?: throw UpdateError("checksum")
        val partial = File(directory, "update.part")
        val finalFile = File(directory, "update.apk")
        try {
            val hash = MessageDigest.getInstance("SHA-256")
            val connection = openDownload(initial)
            var received = 0L
            var lastProgress = 0L
            try {
                connection.inputStream.use { input ->
                    FileOutputStream(partial).use { output ->
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            checkCancelled()
                            val count = input.read(buffer)
                            if (count < 0) break
                            received += count
                            if (received > size) throw UpdateError("checksum")
                            output.write(buffer, 0, count)
                            hash.update(buffer, 0, count)
                            val now = SystemClock.elapsedRealtime()
                            if (now - lastProgress >= 100L || received == size) {
                                lastProgress = now
                                val progress = received
                                activity.runOnUiThread {
                                    if (!closed.get()) channel.invokeMethod("progress",
                                        mapOf("received" to progress, "total" to size))
                                }
                            }
                        }
                    }
                }
            } finally {
                connection.disconnect()
            }
            checkCancelled()
            val actual = hash.digest().joinToString("") { "%02x".format(it.toInt() and 0xff) }
            if (received != size || actual != expected) throw UpdateError("checksum")
            if (!partial.renameTo(finalFile)) throw UpdateError("storage")
            verifyApk(finalFile, version, currentArch)
            checkCancelled()
            return Verified(finalFile, version, currentArch)
        } catch (e: Exception) {
            partial.delete()
            finalFile.delete()
            throw e
        }
    }

    @Suppress("DEPRECATION")
    private fun verifyApk(file: File, version: String, expectedArch: String) {
        val pm = activity.packageManager
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
            PackageManager.GET_SIGNING_CERTIFICATES else PackageManager.GET_SIGNATURES
        val installed = pm.getPackageInfo(activity.packageName, flags)
        val candidate = pm.getPackageArchiveInfo(file.absolutePath, flags)
            ?: throw UpdateError("invalid_apk")
        if (candidate.packageName != activity.packageName ||
            candidate.versionName != version
        ) throw UpdateError("invalid_apk")
        if (versionCode(candidate) <= versionCode(installed)) throw UpdateError("version_code")
        val installedSigners = signers(installed)
        val candidateSigners = signers(candidate)
        if (installedSigners.isEmpty() || installedSigners != candidateSigners) {
            throw UpdateError("signature")
        }
        val candidateAbis = apkAbis(file)
        if (architecture(candidateAbis) != expectedArch ||
            candidateAbis.intersect(Build.SUPPORTED_ABIS.toSet()).isEmpty()
        ) throw UpdateError("architecture")
    }

    @Suppress("DEPRECATION")
    private fun versionCode(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
        else info.versionCode.toLong()

    @Suppress("DEPRECATION")
    private fun signers(info: PackageInfo): Set<String> {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
            info.signingInfo?.apkContentsSigners else info.signatures
        return signatures?.map { signature ->
            MessageDigest.getInstance("SHA-256").digest(signature.toByteArray())
                .joinToString("") { "%02x".format(it.toInt() and 0xff) }
        }?.toSet() ?: emptySet()
    }

    fun close() {
        closed.set(true)
        cancelled.set(true)
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
    }
}
