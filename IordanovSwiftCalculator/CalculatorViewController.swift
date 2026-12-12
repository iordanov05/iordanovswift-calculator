import UIKit

final class CalculatorViewController: UIViewController {
    @IBOutlet private weak var displayCard: UIView!
    @IBOutlet private weak var expressionLabel: UILabel!
    @IBOutlet private weak var resultLabel: UILabel!
    @IBOutlet private weak var keypad: UIStackView!
    @IBOutlet private weak var displayHeight: NSLayoutConstraint!
    @IBOutlet private weak var historyButton: UIButton!

    private var engine = CalculatorEngine()
    private var records: [CalculationRecord] = []
    private let historyStore = HistoryStore()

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
        title = "Калькулятор"
        historyButton.setTitle(nil, for: .normal)
        historyButton.setImage(UIImage(systemName: "clock"), for: .normal)
        historyButton.setPreferredSymbolConfiguration(.init(scale: .large), forImageIn: .normal)
        historyButton.tintColor = .systemBlue
        historyButton.accessibilityLabel = "Прошлые вычисления"
        records = historyStore.load()
        refreshDisplay()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        navigationController?.setNavigationBarHidden(false, animated: animated)
        super.viewWillDisappear(animated)
    }

    @IBAction private func tapKey(_ sender: UIButton) {
        guard let key = sender.currentTitle else { return }
        switch key {
        case "C":
            engine.clear()
        case ",":
            engine.enterDecimalSeparator()
        case "=":
            if let record = engine.evaluate() {
                records.append(record)
                historyStore.save(records)
            }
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

    @IBAction private func openHistory() {
        let history = HistoryViewController(records: records)
        navigationController?.pushViewController(history, animated: true)
    }
}
