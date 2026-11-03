package com.bitchat.android.brand

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bluetooth
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.outlined.StarOutline
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.bitchat.android.R
import com.bitchat.android.core.ui.component.sheet.BitchatBottomSheet
import com.bitchat.android.geohash.ChannelID
import com.bitchat.android.geohash.GeohashBookmarksStore
import com.bitchat.android.geohash.GeohashChannel
import com.bitchat.android.geohash.GeohashChannelLevel
import com.bitchat.android.geohash.LocationChannelManager
import com.bitchat.android.ui.ChatViewModel
import com.bitchat.android.ui.LocationChannelsSheet

private val SheetForest = Color(0xFF174B3C)
private val SheetApricot = Color(0xFFF3A46B)
private val SheetInk = Color(0xFF102C23)
private val SheetRust = Color(0xFF9C4F1D)
private val SheetSelected = Color(0xFFEEF3EF)
private val SheetStarOff = Color(0xFFB8B49F)

private val NearbyLevels = listOf(
    GeohashChannelLevel.NEIGHBORHOOD,
    GeohashChannelLevel.CITY,
    GeohashChannelLevel.PROVINCE,
    GeohashChannelLevel.REGION,
)

/**
 * Passmot's room selector, in place of bitchat's location sheet: around me over Bluetooth,
 * the areas near me over the Internet with a favorite star each, then the favorites.
 * Everything goes through bitchat's LocationChannelManager and bookmarks store; bitchat's own
 * sheet stays one tap away for the map, the street level, notes and a precise place.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BrandRoomsSheet(
    viewModel: ChatViewModel,
    onDismiss: () -> Unit,
    onLocationNotesClick: () -> Unit,
) {
    val context = LocalContext.current
    val locationManager = remember(context) { LocationChannelManager.getInstance(context) }
    val bookmarksStore = remember(context) { GeohashBookmarksStore.getInstance(context) }
    val permissionState by locationManager.permissionState.collectAsStateWithLifecycle()
    val availableChannels by locationManager.availableChannels.collectAsStateWithLifecycle()
    val selected by locationManager.selectedChannel.collectAsStateWithLifecycle()
    val locationNames by locationManager.locationNames.collectAsStateWithLifecycle()
    val appLocationEnabled by locationManager.locationServicesEnabled.collectAsStateWithLifecycle()
    val systemLocationEnabled by locationManager.systemLocationEnabled.collectAsStateWithLifecycle()
    val bookmarks by bookmarksStore.bookmarks.collectAsStateWithLifecycle()
    val bookmarkNames by bookmarksStore.bookmarkNames.collectAsStateWithLifecycle()
    val counts by viewModel.geohashParticipantCounts.collectAsStateWithLifecycle()
    val connectedPeers by viewModel.connectedPeers.collectAsStateWithLifecycle()
    var showMoreOptions by remember { mutableStateOf(false) }
    var permissionRefused by remember { mutableStateOf(false) }

    if (showMoreOptions) {
        LocationChannelsSheet(
            isPresented = true,
            onDismiss = { showMoreOptions = false; onDismiss() },
            onLocationNotesClick = onLocationNotesClick,
            viewModel = viewModel,
        )
        return
    }

    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { result ->
        if (result.values.any { it }) {
            locationManager.syncPermissionState()
            locationManager.enableLocationServices()
        } else {
            permissionRefused = true
        }
    }

    // Same lifecycle as bitchat's sheet: live location while open, people counts sampled.
    DisposableEffect(appLocationEnabled, systemLocationEnabled, permissionState) {
        if (appLocationEnabled && systemLocationEnabled &&
            permissionState == LocationChannelManager.PermissionState.AUTHORIZED
        ) {
            locationManager.enableLocationChannels()
            locationManager.beginLiveRefresh()
        }
        onDispose { locationManager.endLiveRefresh() }
    }
    LaunchedEffect(availableChannels, bookmarks) {
        viewModel.beginGeohashSampling(
            liveLocationGeohashes = availableChannels.map { it.geohash },
            userSelectedGeohashes = bookmarks,
        )
    }
    DisposableEffect(Unit) { onDispose { viewModel.endGeohashSampling() } }

    val nearby = NearbyLevels.mapNotNull { level -> availableChannels.firstOrNull { it.level == level } }
    val favorites = bookmarks.filterNot { gh -> nearby.any { it.geohash == gh } }
    val selectedGeohash = (selected as? ChannelID.Location)?.channel?.geohash

    BitchatBottomSheet(onDismissRequest = onDismiss) {
        Column(
            Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(start = 20.dp, end = 12.dp, top = 8.dp, bottom = 32.dp),
        ) {
            Text(
                text = stringResource(R.string.brand_rooms_section),
                fontSize = 22.sp,
                fontWeight = FontWeight.ExtraBold,
                color = MaterialTheme.colorScheme.onBackground,
                modifier = Modifier.padding(bottom = 10.dp).semantics { heading() },
            )

            MeshRoomRow(
                count = connectedPeers.count { it != viewModel.myPeerID },
                isSelected = selected is ChannelID.Mesh,
                onClick = { locationManager.select(ChannelID.Mesh); onDismiss() },
            )

            SectionLabel(stringResource(R.string.brand_rooms_sheet_nearby))
            if (nearby.isEmpty()) {
                EnableInternetRooms(
                    waiting = appLocationEnabled && systemLocationEnabled &&
                        permissionState == LocationChannelManager.PermissionState.AUTHORIZED,
                    needsSettings = permissionRefused || !systemLocationEnabled,
                    onEnable = {
                        locationManager.enableLocationServices()
                        if (locationManager.syncPermissionState() != LocationChannelManager.PermissionState.AUTHORIZED) {
                            permissionLauncher.launch(
                                arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION, Manifest.permission.ACCESS_FINE_LOCATION)
                            )
                        }
                    },
                    onOpenSettings = {
                        val intent = if (!systemLocationEnabled) {
                            Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
                        } else {
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))
                        }
                        context.startActivity(intent)
                    },
                )
            } else {
                nearby.forEach { channel ->
                    val level = stringResource(levelName(channel.level))
                    val name = locationNames[channel.level]
                    AreaRoomRow(
                        title = if (name != null) stringResource(R.string.brand_rooms_sheet_area_title, level, name) else level,
                        coverage = coverage(channel.geohash.length),
                        count = counts[channel.geohash] ?: 0,
                        isSelected = selectedGeohash == channel.geohash,
                        isFavorite = channel.geohash in bookmarks,
                        onClick = { locationManager.select(ChannelID.Location(channel)); onDismiss() },
                        onToggleFavorite = { bookmarksStore.toggle(channel.geohash) },
                    )
                }
            }

            if (favorites.isNotEmpty()) {
                SectionLabel(stringResource(R.string.brand_rooms_sheet_favorites))
                favorites.forEach { geohash ->
                    LaunchedEffect(geohash) { bookmarksStore.resolveNameIfNeeded(geohash) }
                    val level = GeohashChannelLevel.values().firstOrNull { it.precision == geohash.length } ?: GeohashChannelLevel.CITY
                    AreaRoomRow(
                        title = bookmarkNames[geohash] ?: "#$geohash",
                        coverage = coverage(geohash.length),
                        count = counts[geohash] ?: 0,
                        isSelected = selectedGeohash == geohash,
                        isFavorite = true,
                        onClick = { locationManager.selectManual(GeohashChannel(level, geohash)); onDismiss() },
                        onToggleFavorite = { bookmarksStore.toggle(geohash) },
                    )
                }
            }

            TextButton(onClick = { showMoreOptions = true }, modifier = Modifier.padding(top = 10.dp)) {
                Text(stringResource(R.string.brand_rooms_sheet_more), color = SheetRust, fontWeight = FontWeight.Bold)
            }
        }
    }
}

@Composable
private fun MeshRoomRow(count: Int, isSelected: Boolean, onClick: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        modifier = Modifier
            .fillMaxWidth()
            .padding(end = 8.dp)
            .background(if (isSelected) SheetSelected else Color.Transparent, RoundedCornerShape(12.dp))
            .clickable(onClick = onClick)
            .padding(10.dp),
    ) {
        Box(contentAlignment = Alignment.Center, modifier = Modifier.size(40.dp).background(SheetForest, CircleShape)) {
            Icon(Icons.Filled.Bluetooth, contentDescription = null, tint = SheetApricot, modifier = Modifier.size(20.dp))
        }
        Column(Modifier.weight(1f)) {
            Text(stringResource(R.string.brand_room_title), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onBackground)
            Text(stringResource(R.string.brand_rooms_sheet_mesh_subtitle, count), fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        if (isSelected) Icon(Icons.Filled.Check, contentDescription = null, tint = SheetForest)
    }
}

@Composable
private fun AreaRoomRow(
    title: String,
    coverage: String,
    count: Int,
    isSelected: Boolean,
    isFavorite: Boolean,
    onClick: () -> Unit,
    onToggleFavorite: () -> Unit,
) {
    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth().heightIn(min = 56.dp)) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.weight(1f).clickable(onClick = onClick).padding(vertical = 8.dp),
        ) {
            Column(Modifier.weight(1f)) {
                Text(title, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onBackground, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text(stringResource(R.string.brand_rooms_sheet_people, coverage, count), fontSize = 13.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            if (isSelected) Icon(Icons.Filled.Check, contentDescription = null, tint = SheetForest)
        }
        IconButton(onClick = onToggleFavorite) {
            Icon(
                imageVector = if (isFavorite) Icons.Filled.Star else Icons.Outlined.StarOutline,
                contentDescription = stringResource(if (isFavorite) R.string.brand_rooms_sheet_unfavorite else R.string.brand_rooms_sheet_favorite),
                tint = if (isFavorite) SheetRust else SheetStarOff,
            )
        }
    }
}

/** Internet rooms need the approximate position once; a refusal is fixed in Settings. */
@Composable
private fun EnableInternetRooms(
    waiting: Boolean,
    needsSettings: Boolean,
    onEnable: () -> Unit,
    onOpenSettings: () -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.padding(end = 8.dp, top = 4.dp, bottom = 6.dp)) {
        Text(stringResource(R.string.brand_rooms_sheet_location_explainer), fontSize = 14.sp, color = MaterialTheme.colorScheme.onSurfaceVariant)
        when {
            waiting -> CircularProgressIndicator(color = SheetForest, modifier = Modifier.size(24.dp))
            else -> Button(
                onClick = if (needsSettings) onOpenSettings else onEnable,
                colors = ButtonDefaults.buttonColors(containerColor = SheetApricot, contentColor = SheetInk),
                shape = RoundedCornerShape(12.dp),
                modifier = Modifier.fillMaxWidth().heightIn(min = 44.dp),
            ) {
                Text(
                    stringResource(if (needsSettings) R.string.brand_rooms_sheet_open_settings else R.string.brand_rooms_sheet_enable),
                    fontWeight = FontWeight.Bold,
                )
            }
        }
    }
}

@Composable
private fun SectionLabel(text: String) {
    Text(
        text = text.uppercase(),
        fontSize = 12.sp,
        fontWeight = FontWeight.Bold,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.padding(top = 18.dp, bottom = 2.dp).semantics { heading() },
    )
}

private fun levelName(level: GeohashChannelLevel): Int = when (level) {
    GeohashChannelLevel.BUILDING, GeohashChannelLevel.BLOCK -> R.string.brand_rooms_level_block
    GeohashChannelLevel.NEIGHBORHOOD -> R.string.brand_rooms_level_neighborhood
    GeohashChannelLevel.CITY -> R.string.brand_rooms_level_city
    GeohashChannelLevel.PROVINCE -> R.string.brand_rooms_level_province
    GeohashChannelLevel.REGION -> R.string.brand_rooms_level_region
}

/** Approximate width of a geohash cell, the same table bitchat shows in its own sheet. */
private fun coverage(precision: Int): String {
    val meters = when (precision) {
        2 -> 1_250_000.0
        3 -> 156_000.0
        4 -> 39_100.0
        5 -> 4_890.0
        6 -> 1_220.0
        7 -> 153.0
        8 -> 38.2
        9 -> 4.77
        10 -> 1.19
        else -> if (precision <= 1) 5_000_000.0 else 1.19 * Math.pow(0.25, (precision - 10).toDouble())
    }
    val km = meters / 1000.0
    return when {
        km >= 100 -> "~${String.format(java.util.Locale.getDefault(), "%.0f", km)} km"
        km >= 1 -> "~${String.format(java.util.Locale.getDefault(), "%.1f", km)} km"
        else -> "~${String.format(java.util.Locale.getDefault(), "%.0f", meters)} m"
    }
}
