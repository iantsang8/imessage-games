import XCTest

final class MessagesLoopbackTests: XCTestCase {
    private let messages = XCUIApplication(bundleIdentifier: "com.apple.MobileSMS")

    override func setUpWithError() throws {
        continueAfterFailure = false
        messages.launch()
        // Messages may restore the conversation from the previous test.
        if messages.buttons["BackButton"].waitForExistence(timeout: 2) {
            messages.buttons["BackButton"].tap()
        }
    }

    override func tearDownWithError() throws {
        // XCTest can abort assertions before Swift defer runs; use tearDown.
        capture("Final screen")
        if testRun?.hasSucceeded == false {
            print("MESSAGES_UI_SNAPSHOT\n\(messages.debugDescription)")
        }
    }

    func testBothSides() {
        let marker = "Loopback-\(UUID().uuidString.prefix(8))"
        openConversation("888")
        sendText(marker)
        returnToList()
        openConversation("564")
        assertTranscriptContains(marker)
        capture("Receiver got message")

        let reply = "Reply-\(marker)"
        sendText(reply)
        returnToList()
        openConversation("888")
        assertTranscriptContains(reply)
        capture("Sender got reply")
    }

    func testScoreCardRoundTrip() {
        openConversation("888")
        openGameExtension()
        let prepare = messages.buttons["Prepare score message"]
        XCTAssertTrue(prepare.waitForExistence(timeout: 15), "Extension did not open.")
        prepare.tap()
        XCTAssertTrue(
            messages.staticTexts["Ready—tap Send in Messages."].waitForExistence(timeout: 10),
            "Extension did not prepare the score card."
        )
        tapSend()
        capture("Score 100 sent")

        returnToList()
        openConversation("564")
        openScoreCard(100)
        XCTAssertTrue(
            messages.staticTexts["Received 100. Reply with 150."].waitForExistence(timeout: 15),
            "Receiver did not decode score 100."
        )
        capture("Receiver opened score 100")
        messages.buttons["Prepare score message"].tap()
        XCTAssertTrue(
            messages.staticTexts["Ready—tap Send in Messages."].waitForExistence(timeout: 10)
        )
        tapSend()

        returnToList()
        openConversation("888")
        openScoreCard(150)
        XCTAssertTrue(
            messages.staticTexts["Received 150. Reply with 200."].waitForExistence(timeout: 15),
            "Sender did not decode the score 150 reply."
        )
        capture("Sender opened score 150")
    }

    private var transcript: XCUIElement {
        messages.collectionViews["TranscriptCollectionView"]
    }

    private func assertTranscriptContains(_ text: String) {
        // The actual receiver hierarchy uses CKBalloonTextView.value.
        // Scope to the transcript so the composer cannot cause a false pass.
        let bubble = transcript.textViews.matching(
            NSPredicate(format: "value == %@", text)
        ).firstMatch
        XCTAssertTrue(
            bubble.waitForExistence(timeout: 20),
            "No received bubble containing \(text)."
        )
    }

    private func openConversation(_ number: String) {
        let conversation = messages.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", number)
        ).firstMatch
        XCTAssertTrue(conversation.waitForExistence(timeout: 10), "Conversation \(number) missing.")
        conversation.tap()
        let title = messages.buttons["ConversationTitle"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertTrue(title.label.contains(number), "Wrong conversation: \(title.label)")
    }

    private func sendText(_ text: String) {
        let composer = messages.textFields["messageBodyField"]
        XCTAssertTrue(composer.waitForExistence(timeout: 10), "Composer missing.")
        composer.tap()
        composer.typeText(text)
        tapSend()
    }

    private func tapSend() {
        let send = messages.buttons.matching(
            NSPredicate(format: "identifier == %@ OR label == %@", "sendButton", "Send")
        ).firstMatch
        XCTAssertTrue(send.waitForExistence(timeout: 10), "Send button missing.")
        XCTAssertTrue(send.isEnabled, "Send button disabled.")
        waitUntilHittable(send)
        send.tap()
    }

    private func returnToList() {
        let back = messages.buttons["BackButton"]
        XCTAssertTrue(back.waitForExistence(timeout: 10), "Conversation back button missing.")
        waitUntilHittable(back)
        back.tap()
    }

    private func openGameExtension() {
        let add = messages.buttons["add"]
        XCTAssertTrue(add.waitForExistence(timeout: 10), "Messages apps menu missing.")
        add.tap()
        let game = messages.descendants(matching: .any).matching(
            NSPredicate(format: "label == %@", "Message Games")
        ).firstMatch
        // Newer iOS versions put additional apps below the visible list.
        let menu = messages.collectionViews.matching(
            NSPredicate(format: "identifier != %@", "TranscriptCollectionView")
        ).firstMatch
        for attempt in 0..<6 {
            if game.waitForExistence(timeout: 1) && game.isHittable {
                game.tap()
                return
            }
            capture("Apps menu page \(attempt)")
            let more = messages.descendants(matching: .any).matching(
                NSPredicate(format: "label == %@", "More")
            ).firstMatch
            if more.exists && more.isHittable {
                more.tap()
            } else {
                XCTAssertTrue(menu.exists, "Scrollable apps menu missing.")
                menu.swipeUp()
            }
        }
        XCTFail("Message Games missing after searching the apps menu.")
    }

    private func openScoreCard(_ score: Int) {
        // Session summaries repeat the caption; only the Link opens the card.
        let card = transcript.links.matching(
            NSPredicate(format: "label == %@", "I scored \(score). Beat me!")
        ).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 20), "Score \(score) card missing.")
        waitUntilHittable(card)
        card.tap()
    }

    private func waitUntilHittable(_ element: XCUIElement) {
        // An element may exist in the hierarchy while covered by expanded UI.
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hittable == true"),
            object: element
        )
        XCTAssertEqual(
            XCTWaiter.wait(for: [expectation], timeout: 15),
            .completed,
            "Control exists but is not tappable: \(element)"
        )
    }

    private func capture(_ name: String) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
        let hierarchy = XCTAttachment(string: messages.debugDescription)
        hierarchy.name = "\(name) - controls"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }
}
