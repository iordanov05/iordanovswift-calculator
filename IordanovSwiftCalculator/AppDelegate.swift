import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {}
extension AppDelegate: LongPressGestureAdder {
    func addGestureRecognizer() {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        let navigation = window?.rootViewController as? UINavigationController
        guard let calculator = navigation?.viewControllers.first as? CalculatorViewController,
              calculator.isViewLoaded else { return }
        let host = calculator.expressionGestureHost
        guard host.gestureRecognizers?.contains(where: { $0 is UILongPressGestureRecognizer }) != true else { return }
        let gesture = UILongPressGestureRecognizer(target: calculator,
                                                   action: #selector(CalculatorViewController.handleLongPress(_:)))
        gesture.delegate = self
        host.addGestureRecognizer(gesture)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view {
            if current is UIControl { return false }
            view = current.superview
        }
        return true
    }
}
