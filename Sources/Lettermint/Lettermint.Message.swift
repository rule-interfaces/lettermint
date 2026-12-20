public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Message: JSON.Coded, Hashable, Sendable {
        // swift-linter:disable:next raw concept
        // REASON: Lettermint takes the sender as RFC 5322 text, with or without a display name (https://docs.lettermint.co/api-reference/email/send).
        public var from: String
        public var to: [String]
        public var cc: [String]?
        public var bcc: [String]?
        public var replyTo: [String]?
        public var subject: String
        public var text: String?
        public var html: String?
        public var headers: [String: String]?
        public var attachments: [Attachment]?

        public init(
            from: String,
            to: [String],
            cc: [String]? = nil,
            bcc: [String]? = nil,
            replyTo: [String]? = nil,
            subject: String,
            text: String? = nil,
            html: String? = nil,
            headers: [String: String]? = nil,
            attachments: [Attachment]? = nil
        ) {
            self.from = from
            self.to = to
            self.cc = cc
            self.bcc = bcc
            self.replyTo = replyTo
            self.subject = subject
            self.text = text
            self.html = html
            self.headers = headers
            self.attachments = attachments
        }
    }
}

extension Lettermint.Message {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Attachment: JSON.Coded, Hashable, Sendable {
        public var filename: String
        // swift-linter:disable:next raw concept
        // REASON: Lettermint takes the content of an attachment as Base64 text.
        public var content: String
        // swift-linter:disable:next compound identifier
        // REASON: Lettermint names this field `content_id`, and the snake-case keys of `@Coded` derive that wire key from this name.
        public var contentId: String?

        public init(filename: String, content: String, contentId: String? = nil) {
            self.filename = filename
            self.content = content
            self.contentId = contentId
        }
    }
}
