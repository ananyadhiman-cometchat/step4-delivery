import UIKit

final class LoginViewController: UIViewController {

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView.vertical(spacing: 0)

    private let logoLabel: UILabel = {
        let l = UILabel()
        l.text = "Delivery"
        l.font = .systemFont(ofSize: 34, weight: .bold)
        l.textColor = Theme.primary
        l.textAlignment = .center
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Last-mile logistics platform"
        l.font = .systemFont(ofSize: 15)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        return l
    }()

    private let emailField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Email"
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.borderStyle = .roundedRect
        tf.accessibilityIdentifier = "email-input"
        return tf
    }()

    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Password"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        tf.accessibilityIdentifier = "password-input"
        return tf
    }()

    private let loginButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Sign In"
        config.baseBackgroundColor = Theme.primary
        config.cornerStyle = .medium
        let btn = UIButton(configuration: config)
        btn.accessibilityIdentifier = "login-submit"
        return btn
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.color = .white
        return ai
    }()

    private let errorLabel: UILabel = {
        let l = UILabel()
        l.textColor = Theme.danger
        l.font = .systemFont(ofSize: 14)
        l.textAlignment = .center
        l.numberOfLines = 0
        l.isHidden = true
        return l
    }()

    private let demoSectionView = UIView()
    private var demoButtonsStack: UIStackView?

    // Demo accounts flag: defaults ON (never false in dev)
    private var showDemoAccounts: Bool {
        let env = ProcessInfo.processInfo.environment["ENABLE_DEMO_LOGINS"] ?? "1"
        return env != "0" && env.lowercased() != "false"
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.surface
        setupLayout()
        setupActions()
        setupKeyboardDismiss()
        if showDemoAccounts { setupDemoAccounts() }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Demo/automation hook: `simctl launch <bundle> -DEMO_AUTOLOGIN <role>` logs straight in with the
        // seeded demo account for that role. No-op in normal use (the arg is never present). Lets the
        // pipeline (and this simulator demo) capture logged-in iOS states without UI-tap/Accessibility infra.
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-DEMO_AUTOLOGIN"), i + 1 < args.count,
           let acct = demoAccounts.first(where: { $0.role == args[i + 1] }) {
            emailField.text = acct.email
            passwordField.text = DemoAccount.password
            loginTapped()
        }
    }

    // MARK: - Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 60),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -40),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -48),
        ])

        let logoStack = UIStackView.vertical(spacing: 8)
        logoStack.addArrangedSubview(logoLabel)
        logoStack.addArrangedSubview(subtitleLabel)

        let formCard = makeCard()
        let formStack = UIStackView.vertical(spacing: 12)
        formStack.translatesAutoresizingMaskIntoConstraints = false
        formCard.addSubview(formStack)
        NSLayoutConstraint.activate([
            formStack.topAnchor.constraint(equalTo: formCard.topAnchor, constant: 20),
            formStack.leadingAnchor.constraint(equalTo: formCard.leadingAnchor, constant: 16),
            formStack.trailingAnchor.constraint(equalTo: formCard.trailingAnchor, constant: -16),
            formStack.bottomAnchor.constraint(equalTo: formCard.bottomAnchor, constant: -20),
        ])

        emailField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        passwordField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        loginButton.heightAnchor.constraint(equalToConstant: 48).isActive = true

        formStack.addArrangedSubview(makeLabel("Email"))
        formStack.addArrangedSubview(emailField)
        formStack.addArrangedSubview(makeLabel("Password"))
        formStack.addArrangedSubview(passwordField)
        formStack.addArrangedSubview(errorLabel)
        formStack.addArrangedSubview(loginButton)

        contentStack.addArrangedSubview(logoStack)
        contentStack.setCustomSpacing(40, after: logoStack)
        contentStack.addArrangedSubview(formCard)

        demoSectionView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.addArrangedSubview(demoSectionView)
    }

    private func setupDemoAccounts() {
        let titleLabel = UILabel()
        titleLabel.text = "Demo accounts"
        titleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = .secondaryLabel
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let buttonsStack = UIStackView()
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 8
        buttonsStack.distribution = .fillEqually
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        demoButtonsStack = buttonsStack

        for account in demoAccounts {
            let btn = makeDemoButton(label: account.label, role: account.role)
            btn.addTarget(self, action: #selector(demoFillTapped(_:)), for: .touchUpInside)
            btn.tag = demoAccounts.firstIndex(where: { $0.role == account.role }) ?? 0
            btn.accessibilityIdentifier = "demo-fill-\(account.role)"
            buttonsStack.addArrangedSubview(btn)
        }

        demoSectionView.addSubview(titleLabel)
        demoSectionView.addSubview(buttonsStack)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: demoSectionView.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: demoSectionView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: demoSectionView.trailingAnchor),
            buttonsStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            buttonsStack.leadingAnchor.constraint(equalTo: demoSectionView.leadingAnchor),
            buttonsStack.trailingAnchor.constraint(equalTo: demoSectionView.trailingAnchor),
            buttonsStack.bottomAnchor.constraint(equalTo: demoSectionView.bottomAnchor),
            buttonsStack.heightAnchor.constraint(equalToConstant: 38),
        ])
    }

    private func makeDemoButton(label: String, role: String) -> UIButton {
        var config = UIButton.Configuration.bordered()
        config.title = label
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs
            a.font = UIFont.systemFont(ofSize: 13, weight: .medium)
            return a
        }
        config.cornerStyle = .medium
        config.baseForegroundColor = Theme.primary
        let btn = UIButton(configuration: config)
        return btn
    }

    private func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = Theme.card
        v.layer.cornerRadius = 12
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.06
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 6
        return v
    }

    private func makeLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = .label
        return l
    }

    // MARK: - Actions

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
    }

    private func setupKeyboardDismiss() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func demoFillTapped(_ sender: UIButton) {
        let account = demoAccounts[sender.tag]
        emailField.text = account.email
        passwordField.text = DemoAccount.password
        errorLabel.isHidden = true
        // One-tap demo login (parity with web/android): fill + submit in a single tap.
        loginTapped()
    }

    @objc private func loginTapped() {
        guard let email = emailField.text, !email.isEmpty,
              let password = passwordField.text, !password.isEmpty else {
            showFieldError("Please enter your email and password.")
            return
        }

        setLoading(true)
        AuthService.shared.login(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            self.setLoading(false)

            switch result {
            case .success(let response):
                self.navigateToDashboard(user: response.user)
            case .failure(let error):
                self.showFieldError(error.localizedDescription)
            }
        }
    }

    private func setLoading(_ loading: Bool) {
        loginButton.isEnabled = !loading
        emailField.isEnabled = !loading
        passwordField.isEnabled = !loading
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }

    private func showFieldError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }

    private func navigateToDashboard(user: User) {
        let tabBar = MainTabBarController(user: user)
        guard let scene = view.window?.windowScene,
              let delegate = scene.delegate as? SceneDelegate else {
            view.window?.rootViewController = tabBar
            return
        }
        delegate.window?.rootViewController = tabBar
    }
}
