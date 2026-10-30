package com.bitchat.android.util

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class BrandReleasePolicyTest {
    @Test
    fun `release metadata check stops before network route or client construction`() = runTest {
        val context = ApplicationProvider.getApplicationContext<Context>()
        val client = GitHubReleaseClient(
            context = context,
            awaitRoute = { error("A disabled release feed must never wait for Tor") },
            routedClient = { error("A disabled release feed must never create an HTTP client") }
        )
        assertTrue(client.latestRelease().isFailure)
        assertTrue(DefaultApkDownloadSources.all.isEmpty())
    }

    @Test
    fun `APK download stops before routing`() = runTest {
        val context = ApplicationProvider.getApplicationContext<Context>()
        val result = UniversalApkManager(context).downloadUniversalApk(
            phaseCallback = { error("A disabled download must never enter a network phase") }
        )
        val error = result.exceptionOrNull()
        assertTrue(error is ApkDownloadException && error.reason == ApkDownloadFailureReason.NoSources)
    }
}
