import XCTest

final class MessagesLoopbackTests: XCTestCase {
    private let messages = XCUIApplication(
        bundleIdentifier: "com.apple.MobileSMS"
    )

    // tearDown runs even when a failed assertion aborts the test.
    override func tearDownWithError() throws {
        capture("Final screen")
        if testRun?.hasSucceeded == false {
            print("MESSAGES_UI_FAILURE\n\(messages.debugDescription)")
        }
    }

    func testBothSides() {
        // Stop immediately if a required screen or control is missing.
        continueAfterFailure = false
        messages.launch()


        let marker = "Loopback-\(UUID().uuidString.prefix(8))"

        // These fragments identify the two numbers in your screenshot.
        openConversation("888")
        sendText(marker)

        returnToList()
        openConversation("564")

        // Bubble content is exposed as TextView.value, not StaticText.label.
        let received = messages.collectionViews["TranscriptCollectionView"].textViews.matching(
            NSPredicate(format: "value == %@", marker)
        ).firstMatch

        XCTAssertTrue(
            received.waitForExistence(timeout: 20),
            "The second conversation did not receive the message."
        )
        capture("Receiver got message")

        let reply = "Reply-\(marker)"
        sendText(reply)

        returnToList()
        openConversation("888")

        let returned = messages.collectionViews["TranscriptCollectionView"].textViews.matching(
            NSPredicate(format: "value == %@", reply)
        ).firstMatch

        XCTAssertTrue(
            returned.waitForExistence(timeout: 20),
            "The first conversation did not receive the reply."
        )
        capture("Sender got reply")
    }

    private func openConversation(_ number: String) {
        let conversation = messages.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", number)
        ).firstMatch

        XCTAssertTrue(conversation.waitForExistence(timeout: 10))
        conversation.tap()

        // Verify the opened conversation using its header.
        let title = messages.buttons["ConversationTitle"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertTrue(
            title.label.contains(number),
            "Opened the wrong conversation: \(title.label)"
        )
    }

    private func sendText(_ text: String) {
        // Use the exact field identifier shown in the simulator's control list.
        let composer = messages.textFields["messageBodyField"]
        XCTAssertTrue(
            composer.waitForExistence(timeout: 10),
            "Could not find the message composer."
        )
        composer.tap()
        composer.typeText(text)

        // Match common accessibility names for Messages' Send control.
        let send = messages.buttons.matching(
            NSPredicate(
                format: "identifier == %@ OR label == %@",
                "sendButton", "Send"
            )
        ).firstMatch

        XCTAssertTrue(send.waitForExistence(timeout: 10))
        XCTAssertTrue(send.isEnabled)
        send.tap()
    }

    private func returnToList() {
        let back = messages.buttons["BackButton"]
        XCTAssertTrue(back.waitForExistence(timeout: 10))
        back.tap()
    }

    private func capture(_ name: String) {
        let screenshot = XCTAttachment(
            screenshot: XCUIScreen.main.screenshot()
        )
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)

        // Lists accessible controls so we can diagnose selector mismatches.
        let hierarchy = XCTAttachment(string: messages.debugDescription)
        hierarchy.name = "\(name) - controls"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }
}