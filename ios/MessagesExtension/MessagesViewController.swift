import UIKit     // Native interface elements and layout.
import Messages  // Apple's iMessage extension APIs.

// Inherit Apple's controller to display our interface inside Messages.
// final means other classes cannot inherit from this class.
final class MessagesViewController: MSMessagesAppViewController {

    // private limits access to this class.
    // let defines a constant reference; var defines a changeable value.
    private let statusLabel = UILabel()
    private var score = 100

    // Runs once when this controller's view first loads.
    override func viewDidLoad() {
        super.viewDidLoad() // Keep Apple's inherited setup.
        view.backgroundColor = .systemBackground

        statusLabel.text = "Send a test score of 100"
        statusLabel.numberOfLines = 0 // Allow multiple lines.
        statusLabel.textAlignment = .center

        let button = UIButton(type: .system)
        button.setTitle("Prepare score message", for: .normal)

        // Register a method to run when the user taps this button.
        // #selector identifies a method exposed to Apple's event system.
        button.addTarget(
            self,
            action: #selector(prepareMessage),
            for: .touchUpInside
        )

        // Arrange the label and button vertically.
        let stack = UIStackView(arrangedSubviews: [statusLabel, button])
        stack.axis = .vertical
        stack.spacing = 20

        // Disable automatic frame constraints because we supply our own.
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        // Center vertically, with 24-point margins inside the safe area.
        // The safe area avoids system interface elements.
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.leadingAnchor,
                constant: 24
            ),
            stack.trailingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.trailingAnchor,
                constant: -24
            )
        ])
    }

    // Apple calls this when our extension becomes active.
    override func willBecomeActive(with conversation: MSConversation) {
        readScore(from: conversation)
    }

    // Handle another challenge being selected while we're already open.
    override func didSelect(
        _ message: MSMessage,
        conversation: MSConversation
    ) {
        readScore(from: conversation)
    }

    private func readScore(from conversation: MSConversation) {
        // Optional values may be nil (absent).
        // guard let unwraps each value, or exits if it is absent/invalid.
        guard
            let url = conversation.selectedMessage?.url,
            let components = URLComponents(
                url: url,
                resolvingAgainstBaseURL: false
            ),

            // Find the "score" parameter, e.g. ?score=100.
            // $0 refers to the query item currently being examined.
            let value = components.queryItems?
                .first(where: { $0.name == "score" })?.value,

            // Convert the string to an integer and check its range.
            let receivedScore = Int(value),
            receivedScore >= 0,
            receivedScore <= 1_000_000
        else { return }

        // Temporary test behavior: reply with 50 more than we received.
        score = receivedScore + 50

        // \(...) inserts a value into a Swift string.
        statusLabel.text = "Received \(receivedScore). Reply with \(score)."
    }

    // @objc makes this method available to the button's selector.
    @objc private func prepareMessage() {
        guard let conversation = activeConversation else { return }

        // Continue the selected challenge's session if one exists.
        // ?? supplies a new session when the left-hand value is nil.
        let session = conversation.selectedMessage?.session ?? MSSession()
        let message = MSMessage(session: session)

        // Encode the score in a URL carried by the iMessage.
        // example.com is a placeholder, not a backend we contact here.
        var components = URLComponents()
        components.scheme = "https"
        components.host = "example.com"
        components.path = "/challenge"
        components.queryItems = [
            URLQueryItem(name: "score", value: String(score))
        ]
        message.url = components.url

        // The layout controls the card shown in the conversation.
        let layout = MSMessageTemplateLayout()
        layout.caption = "I scored \(score). Beat me!"
        message.layout = layout
        message.summaryText = layout.caption

        // Prepare a message in the composer; the user taps Send.
        conversation.insert(message) { [weak self] error in
            // weak avoids keeping the controller alive for this callback.
            // UI updates run on the main thread.
            DispatchQueue.main.async {
                self?.statusLabel.text = error?.localizedDescription
                    ?? "Ready—tap Send in Messages."

                // Received cards open expanded; reveal Messages\' Send control.
                if error == nil && self?.presentationStyle == .expanded {
                    self?.requestPresentationStyle(.compact)
                }
            }
        }
    }
}