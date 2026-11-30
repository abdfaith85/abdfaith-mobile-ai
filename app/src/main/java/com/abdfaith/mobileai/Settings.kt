package com.abdfaith.mobileai

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.runBlocking

private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "abdfaith_mobile_ai")

/**
 * App settings + secure on-device storage for the optional cloud key.
 *
 * The cloud key is NEVER hard-coded and NEVER committed. It is entered by
 * the user in Settings and kept in EncryptedSharedPreferences on the device.
 * Preferences (language, dark mode, cloud enabled) live in DataStore.
 */
class AppSettings(private val context: Context) {

    companion object {
        private val KEY_DARK_MODE = booleanPreferencesKey("dark_mode")
        private val KEY_CLOUD_ENABLED = booleanPreferencesKey("cloud_enabled")
        private val KEY_LANGUAGE = stringPreferencesKey("language") // "ar" (default) or "en"
    }

    private fun encryptedPrefs() = EncryptedSharedPreferences.create(
        context,
        "abdfaith_cloud_keys",
        MasterKey.Builder(context).setKeyScheme(MasterKey.KeyScheme.AES256_GCM).build(),
        EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
        EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM
    )

    /** The user's own cloud API key, or null if none was entered. */
    fun cloudKey(): String? =
        encryptedPrefs().getString("cloud_api_key", null)?.takeIf { it.isNotBlank() }

    fun saveCloudKey(key: String) {
        encryptedPrefs().edit().putString("cloud_api_key", key.trim()).apply()
        runBlocking { setCloudEnabled(key.isNotBlank()) }
    }

    fun clearCloudKey() {
        encryptedPrefs().edit().remove("cloud_api_key").apply()
        runBlocking { setCloudEnabled(false) }
    }

    suspend fun isDarkMode(): Boolean =
        context.dataStore.data.map { it[KEY_DARK_MODE] ?: true }.first()

    suspend fun setDarkMode(enabled: Boolean) {
        context.dataStore.edit { it[KEY_DARK_MODE] = enabled }
    }

    suspend fun isCloudEnabled(): Boolean =
        context.dataStore.data.map { it[KEY_CLOUD_ENABLED] ?: false }.first()

    suspend fun setCloudEnabled(enabled: Boolean) {
        context.dataStore.edit { it[KEY_CLOUD_ENABLED] = enabled }
    }

    /** "ar" by default — Arabic-first. */
    suspend fun language(): String =
        context.dataStore.data.map { it[KEY_LANGUAGE] ?: "ar" }.first()

    suspend fun setLanguage(code: String) {
        require(code == "ar" || code == "en")
        context.dataStore.edit { it[KEY_LANGUAGE] = code }
    }
}
