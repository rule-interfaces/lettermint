public import IETF_RFC_5322
public import JSON
import JSON_IETF_RFC_5322
public import JSON_Macros
import Product_Macro

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    @Memberwise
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

    }
}
