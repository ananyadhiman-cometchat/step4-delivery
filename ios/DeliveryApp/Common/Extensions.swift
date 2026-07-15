import UIKit

extension UIViewController {
    func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion?() })
        present(alert, animated: true)
    }

    func showConfirm(title: String, message: String, confirmTitle: String = "Confirm", action: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: .destructive) { _ in action() })
        present(alert, animated: true)
    }
}

extension UIView {
    func pinToEdges(of view: UIView, insets: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: view.topAnchor, constant: insets.top),
            leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -insets.right),
            bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -insets.bottom),
        ])
    }

    func pinToSafeArea(of view: UIView, insets: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: g.topAnchor, constant: insets.top),
            leadingAnchor.constraint(equalTo: g.leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -insets.right),
            bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -insets.bottom),
        ])
    }
}

extension String {
    func isoDateFormatted() -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: self) {
            let fmt = DateFormatter()
            fmt.dateStyle = .medium
            fmt.timeStyle = .short
            return fmt.string(from: date)
        }
        let iso2 = ISO8601DateFormatter()
        if let date = iso2.date(from: self) {
            let fmt = DateFormatter()
            fmt.dateStyle = .medium
            fmt.timeStyle = .short
            return fmt.string(from: date)
        }
        return self
    }
}

extension UITableView {
    func dequeue<T: UITableViewCell>(_ type: T.Type, for indexPath: IndexPath) -> T {
        let id = String(describing: type)
        guard let cell = dequeueReusableCell(withIdentifier: id, for: indexPath) as? T else {
            fatalError("Could not dequeue cell with identifier \(id)")
        }
        return cell
    }

    func register<T: UITableViewCell>(_ type: T.Type) {
        register(type, forCellReuseIdentifier: String(describing: type))
    }
}

extension UIStackView {
    static func vertical(spacing: CGFloat = 8, alignment: UIStackView.Alignment = .fill) -> UIStackView {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = spacing
        sv.alignment = alignment
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }

    static func horizontal(spacing: CGFloat = 8, alignment: UIStackView.Alignment = .center) -> UIStackView {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = spacing
        sv.alignment = alignment
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }
}
