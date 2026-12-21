public import IETF_RFC_5322
public import JSON
import JSON_IETF_RFC_5322
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Message: JSON.Coded, Hashable, Sendable {
        public var from: IETF.RFC.`5322`.Mailbox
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
            from: IETF.RFC.`5322`.Mailbox,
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
