import Foundation
import Testing
@testable import EspansoUICore

@Suite
struct FormRequestTests {
    private func decode(_ json: String) throws -> FormRequest {
        try JSONDecoder().decode(FormRequest.self, from: Data(json.utf8))
    }

    @Test
    func decodesWithDefaultsWhenOnlyLayoutIsGiven() throws {
        let request = try decode(#"{"layout":"Hi [[name]]"}"#)

        #expect(request.protocolVersion == 1)
        #expect(request.title == "espanso")
        #expect(request.layout == "Hi [[name]]")
        #expect(request.fields.isEmpty)
        #expect(request.maxFormWidth == 700)
        #expect(request.maxFormHeight == 500)
    }

    @Test
    func decodesATextField() throws {
        let request = try decode("""
        {
            "layout": "Hi [[name]]",
            "fields": { "name": { "type": "text", "default": "Ada", "multiline": true } }
        }
        """)

        #expect(request.fields["name"] == FormFieldConfig(type: .text(multiline: true), defaultValue: "Ada"))
    }

    @Test
    func decodesATextFieldWithNoExplicitType() throws {
        // "A field that is in layout but not here is a text field with no default" also applies
        // to a field config that only sets `default`, without `type`.
        let request = try decode("""
        {
            "layout": "Hi [[name]]",
            "fields": { "name": { "default": "Ada" } }
        }
        """)

        #expect(request.fields["name"] == FormFieldConfig(type: .text(multiline: false), defaultValue: "Ada"))
    }

    @Test
    func decodesAChoiceField() throws {
        let request = try decode("""
        {
            "layout": "[[topic]]",
            "fields": {
                "topic": { "type": "choice", "default": "Billing", "values": ["Billing", "Support"] }
            }
        }
        """)

        #expect(request.fields["topic"] == FormFieldConfig(
            type: .choice(values: ["Billing", "Support"]),
            defaultValue: "Billing"
        ))
    }

    @Test
    func decodesAListFieldWithADefaultSeparator() throws {
        let request = try decode("""
        {
            "layout": "[[topics]]",
            "fields": { "topics": { "type": "list", "values": ["Billing", "Support"] } }
        }
        """)

        #expect(request.fields["topics"] == FormFieldConfig(
            type: .list(values: ["Billing", "Support"], separator: ", "),
            defaultValue: ""
        ))
    }

    @Test
    func decodesAListFieldWithACustomSeparator() throws {
        let request = try decode("""
        {
            "layout": "[[topics]]",
            "fields": {
                "topics": { "type": "list", "values": ["A", "B"], "default": "A;B", "separator": ";" }
            }
        }
        """)

        #expect(request.fields["topics"] == FormFieldConfig(
            type: .list(values: ["A", "B"], separator: ";"),
            defaultValue: "A;B"
        ))
    }
}
