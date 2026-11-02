package com.bitchat.android.brand

import android.content.Context
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import java.util.Locale

/**
 * French or English for text upstream writes inline in Kotlin rather than in string resources
 * (command replies, blocking notices). Follows the in-app language, then the device language.
 */
object BrandText {
    fun isFrench(): Boolean {
        val appLocales = AppCompatDelegate.getApplicationLocales()
        val language = if (!appLocales.isEmpty) appLocales[0]?.language else Locale.getDefault().language
        return language == "fr"
    }

    fun t(en: String, fr: String): String = if (isFrench()) fr else en
}

/** Passmot speaks French first: set it once on first run, unless a language was already chosen. */
object BrandLanguage {
    private const val PREFS = "passmot_prefs"
    private const val KEY_DEFAULTED = "language_defaulted"

    fun defaultToFrenchOnce(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.getBoolean(KEY_DEFAULTED, false)) return
        prefs.edit().putBoolean(KEY_DEFAULTED, true).apply()
        if (AppCompatDelegate.getApplicationLocales().isEmpty) {
            AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags("fr"))
        }
    }
}
