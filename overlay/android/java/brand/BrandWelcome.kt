package com.bitchat.android.brand

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.bitchat.android.R

/** Product copy inside the upstream scrollable permission screen.
 * No preference, lifecycle, permission request or network activation belongs here.
 * Future onboarding should extend the upstream state machine, not wrap the UI.
 */
@Composable
fun BrandOnboardingContent() {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Image(
            painter = painterResource(R.drawable.brand_handoff),
            contentDescription = null,
            contentScale = ContentScale.Fit,
            modifier = Modifier.widthIn(max = 240.dp).heightIn(max = 160.dp),
        )
        Text(stringResource(R.string.brand_intro_title), style = MaterialTheme.typography.titleMedium)
        Text(stringResource(R.string.brand_intro_body), style = MaterialTheme.typography.bodyMedium)
    }
}
