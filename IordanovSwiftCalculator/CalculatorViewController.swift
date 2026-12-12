import UIKit

final class CalculatorViewController: UIViewController {
    @IBOutlet private weak var displayCard: UIView!
    @IBOutlet private weak var expressionLabel: UILabel!
    @IBOutlet private weak var resultLabel: UILabel!
    @IBOutlet private weak var keypad: UIStackView!
    @IBOutlet private weak var displayHeight: NSLayoutConstraint!

    private var engine = CalculatorEngine()

    override func viewDidLoad() {
        super.viewDidLoad()
        displayCard.clipsToBounds = true
        resultLabel.backgroundColor = .clear
        expressionLabel.backgroundColor = .clear
        resultLabel.font = .systemFont(ofSize: 60)
        resultLabel.adjustsFontSizeToFitWidth = true
        resultLabel.minimumScaleFactor = 0.5
        resultLabel.lineBreakMode = .byTruncatingTail
        expressionLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        resultLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        for row in keypad.arrangedSubviews.compactMap({ $0 as? UIStackView }) {
            for button in row.arrangedSubviews.compactMap({ $0 as? UIButton }) {
                button.titleLabel?.font = .systemFont(ofSize: 30)
            }
        }
        refreshDisplay()
    }

    @IBAction private func tapKey(_ sender: UIButton) {
        guard let key = sender.currentTitle else { return }
        switch key {
        case "C":
            engine.clear()
        case ",":
            engine.enterDecimalSeparator()
        case "=":
            engine.evaluate()
        default:
            if let operation = CalculatorOperation(rawValue: key) {
                engine.chooseOperation(operation)
            } else {
                engine.enterDigit(key)
            }
        }
        refreshDisplay()
    }

    private func refreshDisplay() {
        expressionLabel.text = engine.expressionText
        resultLabel.text = engine.displayText
        resultLabel.textColor = .label
    }
}
