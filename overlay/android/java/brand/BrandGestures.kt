package com.bitchat.android.brand

import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.ui.composed
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import kotlin.math.abs

internal class BrandBackSwipe(startX: Float, edgeWidth: Float, private val slop: Float, private val distance: Float) {
    private var cancelled = startX < 0 || startX > edgeWidth
    private var dragging = false

    fun move(x: Float, y: Float, pointers: Int = 1): Boolean {
        if (pointers != 1 || x < -slop || (abs(y) > slop && abs(y) > abs(x))) cancelled = true
        if (!cancelled && x > slop && x > abs(y) * 1.5f) dragging = true
        return !cancelled && dragging
    }

    fun release(x: Float, y: Float): Boolean = !cancelled && dragging && x >= distance && x > abs(y) * 1.5f
}

fun Modifier.brandEdgeSwipeBack(enabled: Boolean = true, onBack: () -> Unit): Modifier = composed {
    val callback by rememberUpdatedState(onBack)
    val density = LocalDensity.current
    val edge = with(density) { 28.dp.toPx() }
    val distance = with(density) { 80.dp.toPx() }
    pointerInput(enabled, edge, distance) {
        if (!enabled) return@pointerInput
        awaitEachGesture {
            val down = awaitFirstDown(requireUnconsumed = false)
            val swipe = BrandBackSwipe(down.position.x, edge, viewConfiguration.touchSlop, distance)
            var claimed = false
            while (true) {
                val event = awaitPointerEvent(PointerEventPass.Initial)
                val change = event.changes.firstOrNull { it.id == down.id } ?: break
                if (event.changes.size != 1 || change.isConsumed) break
                val movement = change.position - down.position
                if (!change.pressed) {
                    if (claimed) change.consume()
                    if (swipe.release(movement.x, movement.y)) callback()
                    break
                }
                if (swipe.move(movement.x, movement.y)) {
                    claimed = true
                    change.consume()
                }
            }
        }
    }
}
