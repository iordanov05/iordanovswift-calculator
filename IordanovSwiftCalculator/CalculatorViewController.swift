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
    private var piResult: String?
    private var isCalculatingPi = false
    private var surpriseLabel: UILabel?
    private lazy var collapsedDisplayHeight = displayHeight.constant
    private let expressionPreview = ExpressionPreview()
    private var previewIsOpen = false

    var expressionGestureHost: UIView { displayCard }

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
        closePreview(animated: false)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        super.viewWillDisappear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        (UIApplication.shared.delegate as? LongPressGestureAdder)?.addGestureRecognizer()
    }

    @IBAction private func tapKey(_ sender: UIButton) {
        guard let key = sender.currentTitle else { return }
        guard !isCalculatingPi else { return }
        if key == "π" {
            calculatePi()
            return
        }
        piResult = nil
        animateKey(sender)
        let previouslyHadError = engine.hasError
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
        if engine.hasError && !previouslyHadError {
            animateError()
        } else if engine.displayText == "3,141592" && !engine.justFinished {
            showSurprise()
        }
    }

    private func refreshDisplay() {
        expressionLabel.text = piResult == nil ? engine.expressionText : "π"
        resultLabel.text = piResult ?? engine.displayText
        resultLabel.textColor = .label
    }

    @IBAction private func openHistory() {
        let history = HistoryViewController(records: records)
        history.onSelectRecord = { [weak self] record in
            guard let self else { return }
            self.piResult = nil
            self.engine.loadResult(record)
            self.refreshDisplay()
            self.navigationController?.popViewController(animated: true)
        }
        history.onDeleteRecord = { [weak self] record in
            guard let self else { return }
            self.records.removeAll { $0.id == record.id }
            self.historyStore.save(self.records)
        }
        navigationController?.pushViewController(history, animated: true)
    }

    private func calculatePi() {
        guard piResult == nil, !engine.hasError,
              let places = Int(engine.displayText), (0...PiDigits.maximumPlaces).contains(places) else {
            expressionLabel.text = "Введите число знаков от 0 до \(PiDigits.maximumPlaces)"
            return
        }
        isCalculatingPi = true
        expressionLabel.text = "Расчёт π"
        keypad.alpha = 0.65
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = PiDigits.calculate(decimalPlaces: places)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.isCalculatingPi = false
                self.keypad.alpha = 1
                self.engine.clear()
                self.piResult = result
                self.refreshDisplay()
            }
        }
    }

    private func animateKey(_ button: UIButton) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let keyTimes: [NSNumber] = [0, 0.2, 1]
        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.keyTimes = keyTimes
        scale.values = [1, 0.9, 1]
        let opacity = CAKeyframeAnimation(keyPath: "opacity")
        opacity.keyTimes = keyTimes
        opacity.values = [0.4, 0.8, 1]
        let animation = CAAnimationGroup()
        animation.animations = [scale, opacity]
        animation.duration = 1.5
        button.layer.add(animation, forKey: "keyPress")
    }

    private func animateError() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let animation = CABasicAnimation(keyPath: "transform.translation.x")
        animation.fromValue = -5
        animation.toValue = 5
        animation.duration = 0.05
        animation.repeatCount = 5
        animation.autoreverses = true
        resultLabel.layer.add(animation, forKey: "invalidInput")
    }

    private func showSurprise() {
        guard surpriseLabel == nil else { return }
        let label = UILabel()
        label.text = "Вы нашли пасхалку!"
        label.font = .systemFont(ofSize: 20)
        label.textAlignment = .center
        label.backgroundColor = .systemRed
        label.textColor = .white
        label.isUserInteractionEnabled = true
        label.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(closeSurprise)))
        label.translatesAutoresizingMaskIntoConstraints = false
        label.alpha = 0
        displayCard.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerYAnchor.constraint(equalTo: displayCard.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: displayCard.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: displayCard.trailingAnchor, constant: -20),
            label.heightAnchor.constraint(equalToConstant: 52)
        ])
        surpriseLabel = label
        UIView.animateKeyframes(withDuration: 2, delay: 0.5, options: []) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                label.alpha = 1
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                label.transform = CGAffineTransform(translationX: 0, y: -38)
            }
        }
    }

    @objc private func closeSurprise() {
        surpriseLabel?.removeFromSuperview()
        surpriseLabel = nil
    }

    private func closePreview(animated: Bool) {
        guard previewIsOpen else { return }
        previewIsOpen = false
        displayHeight.constant = collapsedDisplayHeight
        let changes = {
            self.expressionLabel.alpha = 1
            self.shared.alpha = 0
            self.view.layoutIfNeeded()
        }
        let finish: (Bool) -> Void = { [weak self] _ in
            guard let self, !self.previewIsOpen else { return }
            self.shared.removeFromSuperview()
        }
        if animated && !UIAccessibility.isReduceMotionEnabled {
            UIView.animate(withDuration: 0.24, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction],
                           animations: changes, completion: finish)
        } else {
            changes()
            finish(true)
        }
    }
}

extension CalculatorViewController: LongPressViewProtocol {
    var shared: UIView { expressionPreview }

    @objc func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
        switch recognizer.state {
        case .began:
            startAnimation()
        case .ended, .cancelled, .failed:
            stopAnimation()
        default:
            break
        }
    }

    func startAnimation() {
        guard !previewIsOpen, let text = expressionLabel.text, !text.isEmpty else { return }
        previewIsOpen = true
        expressionPreview.show(text)
        if shared.superview == nil {
            shared.alpha = 0
            displayCard.addSubview(shared)
            NSLayoutConstraint.activate([
                shared.leadingAnchor.constraint(equalTo: displayCard.leadingAnchor, constant: 20),
                shared.trailingAnchor.constraint(equalTo: displayCard.trailingAnchor, constant: -20),
                shared.topAnchor.constraint(equalTo: expressionLabel.topAnchor),
                shared.bottomAnchor.constraint(equalTo: resultLabel.topAnchor, constant: -8)
            ])
        }
        let availableHeight = view.safeAreaLayoutGuide.layoutFrame.height
        displayHeight.constant = collapsedDisplayHeight + min(112, availableHeight * 0.14)
        UIView.animate(withDuration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.27,
                       delay: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
            self.expressionLabel.alpha = 0
            self.shared.alpha = 1
            self.view.layoutIfNeeded()
        }
    }

    func stopAnimation() {
        closePreview(animated: true)
    }
}
