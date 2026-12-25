public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    public struct MessageAttachmentInput: Hashable, Sendable, JSON.Coded {
        public var filename: String
        public var content: String
        public var contentType: String?
        public var contentId: String?

        public init(filename: String, content: String, contentType: String? = nil, contentId: String? = nil) {
            self.filename = filename
            self.content = content
            self.contentType = contentType
            self.contentId = contentId
        }
    }
}
