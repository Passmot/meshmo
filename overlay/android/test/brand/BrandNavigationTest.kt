package com.bitchat.android.brand

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BrandNavigationTest {
    private fun swipe(start: Float = 10f) = BrandBackSwipe(start, 28f, 8f, 80f)

    @Test fun backRequiresAnEdgeStartAndCompletedHorizontalDrag() {
        val gesture = swipe()
        assertFalse(gesture.release(100f, 0f))
        assertTrue(gesture.move(30f, 2f))
        assertTrue(gesture.release(90f, 4f))
        val middle = swipe(120f)
        assertFalse(middle.move(100f, 0f))
        assertFalse(middle.release(100f, 0f))
    }

    @Test fun verticalScrollCannotTurnIntoBackLater() {
        val gesture = swipe()
        assertFalse(gesture.move(2f, 20f))
        assertFalse(gesture.move(110f, 20f))
        assertFalse(gesture.release(110f, 20f))
    }

    @Test fun shortOrReversedDragDoesNotGoBack() {
        val gesture = swipe()
        assertTrue(gesture.move(100f, 0f))
        assertFalse(gesture.release(30f, 0f))
        val reverse = swipe()
        assertFalse(reverse.move(-30f, 0f))
        assertFalse(reverse.move(100f, 0f))
        assertFalse(reverse.release(100f, 0f))
    }

    @Test fun mapPinchAndDiagonalDragDoNotGoBack() {
        val pinch = swipe()
        assertFalse(pinch.move(100f, 0f, pointers = 2))
        assertFalse(pinch.release(100f, 0f))
        val diagonal = swipe()
        assertFalse(diagonal.move(90f, 80f))
        assertFalse(diagonal.release(90f, 80f))
    }
}
