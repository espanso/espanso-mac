import Foundation

/// Reads newline-delimited JSON from a file handle, one line at a time. Unlike the other
/// windows, the wizard is a conversation: it can't just read all of stdin upfront.
///
/// `@unchecked Sendable` because it runs on a background thread while the wizard waits for
/// espanso's reply, but the conversation is always sequential: there's never more than one
/// `readLine()` in flight.
final class LineReader: @unchecked Sendable {
    private let handle: FileHandle
    private var buffer = Data()

    init(handle: FileHandle = .standardInput) {
        self.handle = handle
    }

    /// Blocks until a full line is available. Returns nil at the end of the input.
    func readLine() -> Data? {
        while true {
            if let index = buffer.firstIndex(of: 0x0A) {
                let line = buffer[..<index]
                buffer.removeSubrange(...index)
                return Data(line)
            }
            let chunk = handle.availableData
            if chunk.isEmpty {
                guard !buffer.isEmpty else { return nil }
                defer { buffer.removeAll() }
                return buffer
            }
            buffer.append(chunk)
        }
    }
}
