import EspansoUICore
import SwiftUI

struct FormView: View {
    @Bindable var viewModel: FormViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(viewModel.rows.enumerated()), id: \.offset) { _, row in
                        rowView(row)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }

            Divider()

            HStack {
                Text("Press Enter to submit, Esc to cancel")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Submit") { viewModel.submit() }
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
    }

    @ViewBuilder
    private func rowView(_ row: [FormToken]) -> some View {
        // A field that's alone on its row (no surrounding text) gets to use the full width,
        // which matters for a multiline text box or a list of checkboxes.
        if row.count == 1, case let .field(name) = row[0] {
            fieldView(name: name)
        } else {
            FlowLayout {
                ForEach(Array(row.enumerated()), id: \.offset) { _, token in
                    switch token {
                    case let .text(text):
                        Text(text)
                    case let .field(name):
                        fieldView(name: name)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func fieldView(name: String) -> some View {
        switch viewModel.fieldConfigs[name]?.type {
        case .text(multiline: false), nil:
            TextField("", text: textBinding(name))
                .textFieldStyle(.roundedBorder)
                .frame(minWidth: 160)

        case .text(multiline: true):
            TextEditor(text: textBinding(name))
                .font(.body)
                .scrollContentBackground(.hidden)
                .padding(6)
                .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(.separator)
                )
                .frame(minWidth: 420, maxWidth: .infinity, minHeight: 90)

        case let .choice(values):
            Picker("", selection: choiceBinding(name)) {
                Text("").tag("")
                ForEach(values, id: \.self) { value in
                    Text(value).tag(value)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .frame(minWidth: 140)

        case let .list(values, _):
            VStack(alignment: .leading, spacing: 4) {
                ForEach(values, id: \.self) { value in
                    Toggle(value, isOn: listBinding(name, value))
                        .toggleStyle(.checkbox)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(.separator)
            )
        }
    }

    private func textBinding(_ name: String) -> Binding<String> {
        Binding(
            get: { viewModel.textValues[name, default: ""] },
            set: { viewModel.textValues[name] = $0 }
        )
    }

    private func choiceBinding(_ name: String) -> Binding<String> {
        Binding(
            get: { viewModel.choiceValues[name, default: ""] },
            set: { viewModel.choiceValues[name] = $0 }
        )
    }

    private func listBinding(_ name: String, _ value: String) -> Binding<Bool> {
        Binding(
            get: { viewModel.listSelections[name, default: []].contains(value) },
            set: { isOn in
                var selection = viewModel.listSelections[name, default: []]
                if isOn {
                    selection.insert(value)
                } else {
                    selection.remove(value)
                }
                viewModel.listSelections[name] = selection
            }
        )
    }
}
