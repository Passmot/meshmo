package com.bitchat.android.brand

/** Display state only: it never starts a transport or infers message delivery. */
enum class BrandRadioState { UNAVAILABLE, DENIED, OFF, LOCATION_OFF, STARTING, READY, PEERS }

internal fun brandRadioState(
    available: Boolean,
    authorized: Boolean,
    enabled: Boolean?,
    locationEnabled: Boolean,
    peers: Int,
): BrandRadioState = when {
    !available -> BrandRadioState.UNAVAILABLE
    !authorized -> BrandRadioState.DENIED
    enabled == null -> BrandRadioState.STARTING
    !enabled -> BrandRadioState.OFF
    !locationEnabled -> BrandRadioState.LOCATION_OFF
    peers > 0 -> BrandRadioState.PEERS
    else -> BrandRadioState.READY
}

internal enum class BrandPrivateStatus { OFFLINE, ENCRYPTED_OFFLINE, INTERNET, SECURED, CONNECTING, NEARBY }

internal fun brandPrivateStatus(session: String?, nearby: Boolean, internet: Boolean): BrandPrivateStatus = when {
    internet -> BrandPrivateStatus.INTERNET
    !nearby -> if (session == "established") BrandPrivateStatus.ENCRYPTED_OFFLINE else BrandPrivateStatus.OFFLINE
    session == "established" -> BrandPrivateStatus.SECURED
    session == "handshaking" -> BrandPrivateStatus.CONNECTING
    else -> BrandPrivateStatus.NEARBY
}
