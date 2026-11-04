import SwiftUI
#if os(iOS)
import UIKit

/// iOS turns off the swipe-from-the-left-edge back gesture when a navigation bar is hidden.
/// Passmot hides it under its paper band (settings, advanced settings), so the gesture is turned
/// back on for any navigation stack that has a page to go back to.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer !== interactivePopGestureRecognizer || viewControllers.count > 1
    }
}
#endif

extension View {
    /// A swipe from the left edge runs `action`, like going back in a navigation stack.
    /// Used where the screen is swapped in place rather than pushed (private chats).
    func brandEdgeSwipeBack(_ action: @escaping () -> Void) -> some View {
        simultaneousGesture(
            DragGesture(minimumDistance: 20, coordinateSpace: .global)
                .onEnded { value in
                    let fromEdge = value.startLocation.x < 28
                    let sideways = value.translation.width > 80 && abs(value.translation.height) < 80
                    if fromEdge && sideways { action() }
                }
        )
    }
}
