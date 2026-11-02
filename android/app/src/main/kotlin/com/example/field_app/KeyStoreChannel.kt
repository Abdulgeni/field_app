package com.example.field_app

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodCall
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Bridge to Android's hardware-backed KeyStore.
 * Stores one encrypted blob: AES-GCM with a KeyStore-backed key.
 * Exposed via MethodChannel so Flutter's SecureKeyStore can read/write
 * the DB encryption key without depending on the buggy
 * flutter_secure_storage plugin on Android 14.
 */
class KeyStoreChannel(private val context: Context) : MethodCallHandler {
    private val androidKeyStore: KeyStore =
        KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private val keyAlias = "field_app_db_key_v1"
    private val prefsName = "field_app_secure_keys"
    private val blobKey = "db_key_blob"

    private fun ensureKey(): SecretKey {
        val existing = androidKeyStore.getEntry(keyAlias, null) as? KeyStore.SecretKeyEntry
        if (existing != null) return existing.secretKey
        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore"
        )
        generator.init(
            KeyGenParameterSpec.Builder(
                keyAlias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build()
        )
        return generator.generateKey()
    }

    private fun read(): String? {
        val prefs = context.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
        val stored = prefs.getString(blobKey, null) ?: return null
        val parts = stored.split(":")
        if (parts.size != 2) return null
        val iv = Base64.decode(parts[0], Base64.NO_WRAP)
        val ciphertext = Base64.decode(parts[1], Base64.NO_WRAP)
        val key = ensureKey()
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, iv))
        return String(cipher.doFinal(ciphertext), Charsets.UTF_8)
    }

    private fun write(value: String) {
        val key = ensureKey()
        // Android 14 rejects caller-supplied IVs on encrypt for keys with
        // randomized encryption required (the default). Let the keystore
        // generate it, then extract via cipher.iv.
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        val iv = cipher.iv
        val ciphertext = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        val blob = Base64.encodeToString(iv, Base64.NO_WRAP) + ":" +
                   Base64.encodeToString(ciphertext, Base64.NO_WRAP)
        context.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
            .edit().putString(blobKey, blob).apply()
    }

    private fun delete() {
        context.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
            .edit().remove(blobKey).apply()
        if (androidKeyStore.containsAlias(keyAlias)) {
            androidKeyStore.deleteEntry(keyAlias)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "read" -> result.success(read())
                "write" -> {
                    val value = call.argument<String>("value")
                    if (value == null) { result.error("E_ARG", "value required", null); return }
                    write(value); result.success(null)
                }
                "delete" -> { delete(); result.success(null) }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("E_KEYSTORE", e.message ?: "keystore error", null)
        }
    }
}
