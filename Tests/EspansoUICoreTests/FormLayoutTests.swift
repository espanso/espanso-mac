import Testing
@testable import EspansoUICore

@Suite
struct FormLayoutTests {
    @Test
    func parsesTextAndAFieldAndSkipsBlankLines() {
        let layout = "Hey [[name]],\nHow are you?\n  \nCheers"

        let rows = FormLayout.parse(layout)

        #expect(rows == [
            [.text("Hey "), .field("name"), .text(",")],
            [.text("How are you?")],
            [.text("Cheers")],
        ])
    }

    @Test
    func parsesSeveralFieldsOnOneRow() {
        let rows = FormLayout.parse("Hey [[name]] [[surname]],")

        #expect(rows == [
            [.text("Hey "), .field("name"), .text(" "), .field("surname"), .text(",")],
        ])
    }

    @Test
    func acceptsTheLegacyBraceSyntax() {
        let rows = FormLayout.parse("Hey {{name}},\nHow are you?\n  \nCheers")

        #expect(rows == [
            [.text("Hey "), .field("name"), .text(",")],
            [.text("How are you?")],
            [.text("Cheers")],
        ])
    }

    @Test
    func aFieldAloneOnItsRowIsItsOwnRow() {
        let rows = FormLayout.parse("[[name]]")

        #expect(rows == [[.field("name")]])
    }

    @Test
    func anUnclosedMarkerIsPlainText() {
        let rows = FormLayout.parse("Hey [[name, how are you?")

        #expect(rows == [[.text("Hey [[name, how are you?")]])
    }

    @Test
    func emptyLayoutHasNoRows() {
        #expect(FormLayout.parse("") == [])
        #expect(FormLayout.parse("\n\n   \n") == [])
    }
}
