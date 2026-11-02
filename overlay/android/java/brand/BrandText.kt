package com.bitchat.android.brand

import android.content.Context

/**
 * String resources for text upstream writes inline in Kotlin (command replies, blocking notices).
 * The wording lives in the brand.xml string resources, so the app follows the device language.
 */
object BrandText {
    @Volatile
    private var appContext: Context? = null

    fun init(context: Context) {
        appContext = context.applicationContext
    }

    fun s(id: Int, vararg args: Any?): String =
        appContext?.getString(id, *args) ?: error("BrandText.init was not called")
}
