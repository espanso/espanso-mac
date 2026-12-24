import Testing
@testable import EspansoUICore

@Suite
struct TextviewOptionsTests {
    @Test
    func parsesTitleAndFilePath() {
        let options = TextviewOptions.parse(["--title", "Espanso Logs", "-i", "/tmp/log.txt"])

        #expect(options == TextviewOptions(title: "Espanso Logs", inputPath: "/tmp/log.txt"))
    }

    @Test
    func parsesStdinMarker() {
        let options = TextviewOptions.parse(["--title", "Some title", "-i", "-"])

        #expect(options == TextviewOptions(title: "Some title", inputPath: "-"))
    }

    @Test
    func acceptsTheFlagsInEitherOrder() {
        let options = TextviewOptions.parse(["-i", "-", "--title", "Some title"])

        #expect(options == TextviewOptions(title: "Some title", inputPath: "-"))
    }

    @Test
    func defaultsToAnEmptyTitleWhenMissing() {
        let options = TextviewOptions.parse(["-i", "-"])

        #expect(options == TextviewOptions(title: "", inputPath: "-"))
    }

    @Test
    func failsWithoutTheInputFlag() {
        let options = TextviewOptions.parse(["--title", "Some title"])

        #expect(options == nil)
    }

    @Test
    func failsWhenAFlagIsMissingItsValue() {
        #expect(TextviewOptions.parse(["--title"]) == nil)
        #expect(TextviewOptions.parse(["-i"]) == nil)
        #expect(TextviewOptions.parse(["-i", "-", "--title"]) == nil)
    }

    @Test
    func ignoresUnknownFlags() {
        let options = TextviewOptions.parse(["--unknown", "value", "-i", "-"])

        #expect(options == TextviewOptions(title: "", inputPath: "-"))
    }
}
