package com.bitchat.android.brand

import org.junit.Assert.assertEquals
import org.junit.Test

class BrandConnectionStateTest {
    @Test fun oldPeersDoNotHideRevokedPermissionsOrDisabledRadio() {
        assertEquals(BrandRadioState.DENIED, brandRadioState(true, false, true, true, 4))
        assertEquals(BrandRadioState.OFF, brandRadioState(true, true, false, true, 4))
        assertEquals(BrandRadioState.LOCATION_OFF, brandRadioState(true, true, true, false, 4))
    }

    @Test fun unknownStateDoesNotClaimThatScanningWorks() {
        assertEquals(BrandRadioState.STARTING, brandRadioState(true, true, null, true, 0))
        assertEquals(BrandRadioState.READY, brandRadioState(true, true, true, true, 0))
    }

    @Test fun unavailableAdapterDoesNotLookLikePermissionDenial() {
        assertEquals(BrandRadioState.UNAVAILABLE, brandRadioState(false, false, null, false, 0))
    }

    @Test fun radioStateFollowsRecovery() {
        assertEquals(BrandRadioState.PEERS, brandRadioState(true, true, true, true, 2))
        assertEquals(BrandRadioState.READY, brandRadioState(true, true, true, true, 0))
    }

    @Test fun rememberedEncryptionDoesNotHideDisconnection() {
        assertEquals(BrandPrivateStatus.ENCRYPTED_OFFLINE, brandPrivateStatus("established", false, false))
        assertEquals(BrandPrivateStatus.OFFLINE, brandPrivateStatus("handshaking", false, false))
        assertEquals(BrandPrivateStatus.SECURED, brandPrivateStatus("established", true, false))
    }

    @Test fun internetAndHandshakeRemainDistinct() {
        assertEquals(BrandPrivateStatus.INTERNET, brandPrivateStatus(null, false, true))
        assertEquals(BrandPrivateStatus.CONNECTING, brandPrivateStatus("handshaking", true, false))
        assertEquals(BrandPrivateStatus.NEARBY, brandPrivateStatus(null, true, false))
    }
}
