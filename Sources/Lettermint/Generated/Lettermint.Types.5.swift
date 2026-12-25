public import IETF_RFC_4648
public import JSON
import JSON_IETF_RFC_4648
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    public struct MessageAttachmentInput: Hashable, Sendable, JSON.Coded {
        public var filename: String
        public var content: IETF.RFC.`4648`.Base64.Bytes
        public var contentType: String?
        public var contentId: String?

        public init(filename: String, content: IETF.RFC.`4648`.Base64.Bytes, contentType: String? = nil, contentId: String? = nil) {
            self.filename = filename
            self.content = content
            self.contentType = contentType
            self.contentId = contentId
        }
    }
}
