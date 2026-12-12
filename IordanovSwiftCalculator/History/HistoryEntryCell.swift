import UIKit

final class HistoryEntryCell: UITableViewCell {
    static let reuseIdentifier = "HistoryEntryCell"

    @IBOutlet private weak var expressionLabel: UILabel!
    @IBOutlet private weak var resultLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        expressionLabel.font = .preferredFont(forTextStyle: .subheadline)
        expressionLabel.adjustsFontForContentSizeCategory = true
        expressionLabel.textColor = .secondaryLabel
        resultLabel.font = .preferredFont(forTextStyle: .title2)
        resultLabel.adjustsFontForContentSizeCategory = true
        resultLabel.textColor = .label
        isAccessibilityElement = true
    }

    func apply(_ record: CalculationRecord) {
        expressionLabel.text = record.expression
        resultLabel.text = record.result
        accessibilityLabel = "\(record.expression), результат \(record.result)"
    }
}
