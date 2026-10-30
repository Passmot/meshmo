package com.bitchat.android.brand

import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import com.bitchat.android.R
import com.bitchat.android.ui.ChatViewModel
import com.bitchat.android.ui.DataManager

private const val NICKNAME_MAX_LENGTH = 24

/**
 * First-launch welcome in three steps: what Passmot is, the name people see, then Bluetooth.
 * Pure UI inside the upstream permission screen: the last button calls the same
 * [onContinue] as upstream, so the onboarding state machine and permission requests are unchanged.
 */
@Composable
fun BrandOnboarding(modifier: Modifier, onContinue: () -> Unit) {
    var step by rememberSaveable { mutableIntStateOf(0) }
    var name by rememberSaveable { mutableStateOf("") }
    val context = LocalContext.current

    BackHandler(enabled = step > 0) { step -= 1 }

    Column(modifier = modifier.padding(24.dp)) {
        Column(
            modifier = Modifier
                .weight(1f)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(20.dp),
        ) {
            StepDots(current = step, count = 3)
            when (step) {
                0 -> StepContent(
                    image = R.drawable.passmot_illustration_mains_transmission,
                    title = stringResource(R.string.brand_welcome_title),
                    body = stringResource(R.string.brand_welcome_body),
                )
                1 -> {
                    StepContent(
                        image = R.drawable.passmot_illustration_choix_du_nom,
                        title = stringResource(R.string.brand_name_title),
                        body = stringResource(R.string.brand_name_body),
                        // The ivory note needs a tinted backdrop to stand out from the ivory screen.
                        backdrop = true,
                    )
                    OutlinedTextField(
                        value = name,
                        onValueChange = { name = it.take(NICKNAME_MAX_LENGTH) },
                        label = { Text(stringResource(R.string.brand_name_label)) },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(
                            capitalization = KeyboardCapitalization.Words,
                            imeAction = ImeAction.Done,
                        ),
                        keyboardActions = KeyboardActions(onDone = {
                            applyNickname(context, name)
                            step = 2
                        }),
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                else -> {
                    StepContent(
                        image = R.drawable.passmot_illustration_main_accueillir,
                        title = stringResource(R.string.brand_bluetooth_title),
                        body = stringResource(R.string.brand_bluetooth_body),
                    )
                    Text(
                        text = stringResource(R.string.brand_bluetooth_details),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
        }

        Spacer(Modifier.height(16.dp))
        Button(
            onClick = {
                when (step) {
                    0 -> step = 1
                    1 -> { applyNickname(context, name); step = 2 }
                    else -> onContinue()
                }
            },
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 52.dp),
            shape = RoundedCornerShape(26.dp),
        ) {
            Text(
                text = stringResource(
                    when (step) {
                        0 -> R.string.brand_welcome_action
                        1 -> R.string.brand_name_action
                        else -> R.string.brand_bluetooth_action
                    }
                ),
                fontSize = 16.sp,
                fontWeight = FontWeight.SemiBold,
            )
        }
        if (step == 1) {
            TextButton(
                onClick = { step = 2 },
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(min = 48.dp),
            ) {
                Text(stringResource(R.string.brand_name_skip))
            }
        }
    }
}

@Composable
private fun StepContent(image: Int, title: String, body: String, backdrop: Boolean = false) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Image(
            painter = painterResource(image),
            contentDescription = null,
            contentScale = ContentScale.Fit,
            modifier = Modifier
                .fillMaxWidth()
                .then(
                    if (backdrop) Modifier
                        .background(MaterialTheme.colorScheme.primaryContainer, RoundedCornerShape(20.dp))
                        .padding(12.dp)
                    else Modifier
                )
                .heightIn(max = 220.dp),
        )
        Text(
            text = title,
            style = MaterialTheme.typography.headlineLarge.copy(fontSize = 30.sp, lineHeight = 36.sp),
            fontWeight = FontWeight.ExtraBold,
            color = MaterialTheme.colorScheme.onBackground,
            modifier = Modifier.semantics { heading() },
        )
        Text(
            text = body,
            style = MaterialTheme.typography.bodyLarge,
            color = MaterialTheme.colorScheme.onBackground,
        )
    }
}

@Composable
private fun StepDots(current: Int, count: Int) {
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
        repeat(count) { index ->
            Box(
                Modifier
                    .size(if (index == current) 10.dp else 8.dp)
                    .background(
                        color = if (index == current) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline,
                        shape = CircleShape,
                    )
            )
        }
    }
}

/**
 * Saves the chosen name through the live ChatViewModel when it exists, so the header and the
 * next announce use it; otherwise only persists it for the next launch. Blank keeps the default.
 */
private fun applyNickname(context: android.content.Context, raw: String) {
    val name = raw.trim()
    if (name.isEmpty()) return
    var base = context
    while (base !is ComponentActivity && base is android.content.ContextWrapper) base = base.baseContext
    val activity = base as? ComponentActivity
    val existing = activity?.let {
        runCatching {
            ViewModelProvider(it.viewModelStore, object : ViewModelProvider.Factory {
                override fun <T : ViewModel> create(modelClass: Class<T>): T =
                    throw IllegalStateException("ChatViewModel not created yet")
            })[ChatViewModel::class.java]
        }.getOrNull()
    }
    if (existing != null) existing.setNickname(name) else DataManager(context).saveNickname(name)
}
