import UIKit

final class HistoryViewController: UIViewController {
    private let latestRecord: CalculationRecord?

    init(records: [CalculationRecord]) {
        latestRecord = records.last
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("Use init(records:)")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Прошлые вычисления"
        view.backgroundColor = .systemGray6

        let resultLabel = UILabel()
        resultLabel.font = .preferredFont(forTextStyle: .largeTitle)
        resultLabel.adjustsFontForContentSizeCategory = true
        resultLabel.textAlignment = .center
        resultLabel.adjustsFontSizeToFitWidth = true
        resultLabel.minimumScaleFactor = 0.4
        resultLabel.textColor = .label
        resultLabel.text = latestRecord?.result ?? "NoData"
        resultLabel.accessibilityIdentifier = "historyLatestResult"

        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(resultLabel)

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            resultLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 24),
            resultLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -24),
            resultLabel.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor)
        ])
    }
}
