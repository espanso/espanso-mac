import Testing
@testable import EspansoUICore

@MainActor
@Suite
struct FormViewModelTests {
    @Test
    func unconfiguredFieldIsAPlainTextFieldWithNoDefault() {
        let viewModel = FormViewModel(request: FormRequest(layout: "Hi [[name]]")) { _ in }

        #expect(viewModel.fieldConfigs["name"] == .text())
        #expect(viewModel.textValues["name"] == "")
    }

    @Test
    func textFieldStartsWithItsDefault() {
        let request = FormRequest(
            layout: "Hi [[name]]",
            fields: ["name": .text(default: "Ada")]
        )

        let viewModel = FormViewModel(request: request) { _ in }

        #expect(viewModel.textValues["name"] == "Ada")
    }

    @Test
    func choiceFieldSelectsItsDefaultWhenItIsAnOption() {
        let request = FormRequest(
            layout: "[[topic]]",
            fields: ["topic": FormFieldConfig(type: .choice(values: ["Billing", "Support"]), defaultValue: "Billing")]
        )

        let viewModel = FormViewModel(request: request) { _ in }

        #expect(viewModel.choiceValues["topic"] == "Billing")
    }

    @Test
    func choiceFieldIgnoresADefaultThatIsNotAnOption() {
        let request = FormRequest(
            layout: "[[topic]]",
            fields: ["topic": FormFieldConfig(type: .choice(values: ["Billing", "Support"]), defaultValue: "Nope")]
        )

        let viewModel = FormViewModel(request: request) { _ in }

        #expect(viewModel.choiceValues["topic"] == "")
    }

    @Test
    func listFieldPreselectsItsDefaultValues() {
        let request = FormRequest(
            layout: "[[topics]]",
            fields: [
                "topics": FormFieldConfig(
                    type: .list(values: ["A", "B", "C"], separator: ", "),
                    defaultValue: "A, C"
                ),
            ]
        )

        let viewModel = FormViewModel(request: request) { _ in }

        #expect(viewModel.listSelections["topics"] == ["A", "C"])
    }

    @Test
    func submitSendsEveryFieldInLayoutOrder() {
        let request = FormRequest(
            layout: "[[name]] [[topic]]",
            fields: ["topic": FormFieldConfig(type: .choice(values: ["Billing", "Support"]), defaultValue: "Billing")]
        )
        var sent: [String: String]?
        let viewModel = FormViewModel(request: request) { sent = $0 }
        viewModel.textValues["name"] = "Ada"

        viewModel.submit()

        #expect(sent == ["name": "Ada", "topic": "Billing"])
    }

    @Test
    func submitJoinsSelectedListValuesInTheirConfiguredOrder() {
        let request = FormRequest(
            layout: "[[topics]]",
            fields: ["topics": FormFieldConfig(type: .list(values: ["A", "B", "C"], separator: "; "))]
        )
        var sent: [String: String]?
        let viewModel = FormViewModel(request: request) { sent = $0 }
        // Select out of order: the answer should still follow `values`' order, not selection order.
        viewModel.listSelections["topics"] = ["C", "A"]

        viewModel.submit()

        #expect(sent?["topics"] == "A; C")
    }

    @Test
    func submitOnlySendsOnce() {
        var sendCount = 0
        let viewModel = FormViewModel(request: FormRequest(layout: "[[name]]")) { _ in sendCount += 1 }

        viewModel.submit()
        viewModel.submit()
        viewModel.cancel()

        #expect(sendCount == 1)
    }

    @Test
    func cancelSendsAnEmptyAnswer() {
        var sent: [String: String]?
        let viewModel = FormViewModel(request: FormRequest(layout: "[[name]]")) { sent = $0 }

        viewModel.cancel()

        #expect(sent == [:])
    }

    @Test
    func submitAndCancelBothCallOnCloseOnce() {
        var closeCount = 0
        let viewModel = FormViewModel(request: FormRequest(layout: "[[name]]")) { _ in }
        viewModel.onClose = { closeCount += 1 }

        viewModel.submit()
        viewModel.cancel()

        #expect(closeCount == 1)
    }
}
