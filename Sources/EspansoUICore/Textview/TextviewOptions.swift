/// The command-line arguments of the `textview` window: `--title <title> -i <path>`, in any
/// order. Unlike every other window, there's no JSON request: the text itself is the payload,
/// plain, either on stdin (`-i -`) or in the file at `-i <path>`.
public struct TextviewOptions: Equatable, Sendable {
    public var title: String
    /// `-` means stdin; anything else is a file path.
    public var inputPath: String

    public init(title: String, inputPath: String) {
        self.title = title
        self.inputPath = inputPath
    }

    /// Parses the arguments after the `textview` subcommand. `-i` is the only required flag:
    /// without it there is nothing to show. A missing `--title` defaults to an empty title.
    public static func parse(_ arguments: some Sequence<String>) -> TextviewOptions? {
        var title = ""
        var inputPath: String?

        var iterator = arguments.makeIterator()
        while let argument = iterator.next() {
            switch argument {
            case "--title":
                guard let value = iterator.next() else { return nil }
                title = value
            case "-i":
                guard let value = iterator.next() else { return nil }
                inputPath = value
            default:
                break
            }
        }

        guard let inputPath else { return nil }
        return TextviewOptions(title: title, inputPath: inputPath)
    }
}
