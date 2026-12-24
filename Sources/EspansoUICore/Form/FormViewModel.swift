import Foundation
import Observation

/// Drives the form: the rows to show, the current value of every field, and the single answer
/// sent once, on submit or on cancel.
@MainActor
@Observable
public final class FormViewModel {
    public let rows: [[FormToken]]
    /// Every field name, in the order it first appears in `layout`.
    public let fieldNames: [String]
    /// Every field's resolved config: from `request.fields`, or a plain text field with no
    /// default for one `layout` mentions but `request.fields` doesn't.
    public let fieldConfigs: [String: FormFieldConfig]

    private let send: ([String: String]) -> Void
    public private(set) var isAnswered = false
    /// Called once, right after `send`, whichever of `submit()` or `cancel()` ran first.
    public var onClose: (() -> Void)?

    public var textValues: [String: String]
    public var choiceValues: [String: String]
    public var listSelections: [String: Set<String>]

    public init(request: FormRequest, send: @escaping ([String: String]) -> Void) {
        let rows = FormLayout.parse(request.layout)
        self.rows = rows
        self.send = send

        var names: [String] = []
        var configs: [String: FormFieldConfig] = [:]
        for row in rows {
            for token in row {
                guard case let .field(name) = token, configs[name] == nil else { continue }
                names.append(name)
                configs[name] = request.fields[name] ?? .text()
            }
        }
        fieldNames = names
        fieldConfigs = configs

        var text: [String: String] = [:]
        var choice: [String: String] = [:]
        var list: [String: Set<String>] = [:]
        for name in names {
            switch configs[name]?.type {
            case .text:
                text[name] = configs[name]?.defaultValue ?? ""
            case let .choice(values):
                let defaultValue = configs[name]?.defaultValue ?? ""
                choice[name] = values.contains(defaultValue) ? defaultValue : ""
            case let .list(values, separator):
                let defaultValue = configs[name]?.defaultValue ?? ""
                let preselected = Self.split(defaultValue, by: separator)
                list[name] = Set(preselected.filter(values.contains))
            case nil:
                break
            }
        }
        textValues = text
        choiceValues = choice
        listSelections = list
    }

    public func submit() {
        guard !isAnswered else { return }
        isAnswered = true
        send(answer())
        onClose?()
    }

    public func cancel() {
        guard !isAnswered else { return }
        isAnswered = true
        send([:])
        onClose?()
    }

    private func answer() -> [String: String] {
        var answer: [String: String] = [:]
        for name in fieldNames {
            switch fieldConfigs[name]?.type {
            case .text:
                answer[name] = textValues[name, default: ""]
            case .choice:
                answer[name] = choiceValues[name, default: ""]
            case let .list(values, separator):
                let selected = listSelections[name, default: []]
                answer[name] = values.filter(selected.contains).joined(separator: separator)
            case nil:
                answer[name] = ""
            }
        }
        return answer
    }

    /// Like `components(separatedBy:)`, but doesn't trap on an empty separator.
    private static func split(_ value: String, by separator: String) -> [String] {
        guard !value.isEmpty else { return [] }
        guard !separator.isEmpty else { return [value] }
        return value.components(separatedBy: separator)
    }
}
