import UIKit

protocol LongPressViewProtocol: AnyObject {
    var shared: UIView { get }
    func startAnimation()
    func stopAnimation()
}

protocol LongPressGestureAdder: UIGestureRecognizerDelegate {
    func addGestureRecognizer()
}

final class ExpressionPreview: UITextView {
    init() {
        super.init(frame: .zero, textContainer: nil)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        textColor = .label
        font = .monospacedDigitSystemFont(ofSize: 20, weight: .medium)
        textAlignment = .right
        isEditable = false
        isSelectable = false
        textContainerInset = .zero
        textContainer.lineFragmentPadding = 0
        textContainer.lineBreakMode = .byWordWrapping
        accessibilityLabel = "Полное выражение"
    }

    required init?(coder: NSCoder) {
        nil
    }

    func show(_ expression: String) {
        text = expression
        setContentOffset(.zero, animated: false)
    }
}
