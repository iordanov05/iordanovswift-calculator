import UIKit

final class HistoryViewController: UIViewController {
    var onSelectRecord: ((CalculationRecord) -> Void)?
    var onDeleteRecord: ((CalculationRecord) -> Void)?

    private var records: [CalculationRecord]
    private let tableView = UITableView(frame: .zero, style: .plain)

    init(records: [CalculationRecord]) {
        self.records = Array(records.reversed())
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

        tableView.backgroundColor = .clear
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 0)
        tableView.tableFooterView = UIView()
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 90
        tableView.allowsSelection = onSelectRecord != nil
        tableView.dataSource = self
        tableView.delegate = self
        tableView.accessibilityIdentifier = "calculationHistory"
        tableView.register(
            UINib(nibName: HistoryEntryCell.reuseIdentifier, bundle: nil),
            forCellReuseIdentifier: HistoryEntryCell.reuseIdentifier
        )
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        updateEmptyState()
    }

    private func updateEmptyState() {
        guard records.isEmpty else {
            tableView.backgroundView = nil
            return
        }

        let message = UILabel()
        message.font = .preferredFont(forTextStyle: .body)
        message.adjustsFontForContentSizeCategory = true
        message.textAlignment = .center
        message.numberOfLines = 0
        message.text = "Вычислений пока нет"
        message.textColor = .secondaryLabel
        let container = UIView()
        message.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(message)
        NSLayoutConstraint.activate([
            message.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 24),
            message.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            message.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        tableView.backgroundView = container
    }
}

extension HistoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        records.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: HistoryEntryCell.reuseIdentifier, for: indexPath)
        (cell as? HistoryEntryCell)?.apply(records[indexPath.row])
        cell.selectionStyle = onSelectRecord == nil ? .none : .default
        cell.accessibilityTraits = onSelectRecord == nil ? .staticText : .button
        cell.accessibilityHint = onSelectRecord == nil ? nil : "Подставляет результат в калькулятор"
        return cell
    }
}

extension HistoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelectRecord?(records[indexPath.row])
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard let onDeleteRecord else { return nil }
        let record = records[indexPath.row]
        let action = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, finish in
            guard let self, let index = records.firstIndex(where: { $0.id == record.id }) else {
                finish(false)
                return
            }
            records.remove(at: index)
            onDeleteRecord(record)
            tableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
            updateEmptyState()
            finish(true)
        }
        return UISwipeActionsConfiguration(actions: [action])
    }
}
