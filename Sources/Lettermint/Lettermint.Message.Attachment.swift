public import IETF_RFC_4648
public import ISO_9945_Kernel_File
public import JSON
import JSON_IETF_RFC_4648
import JSON_ISO_9945
public import JSON_Macros

extension Lettermint.Message {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Attachment: JSON.Coded, Hashable, Sendable {
        public var filename: ISO.`9945`.Filename
        public var content: IETF.RFC.`4648`.Base64.Bytes
        // swift-linter:disable:next compound identifier
        // REASON: Lettermint names this field `content_id`, and the snake-case keys of `@Coded` derive that wire key from this name.
        public var contentId: Swift::String?

        public init(filename: ISO.`9945`.Filename, content: IETF.RFC.`4648`.Base64.Bytes, contentId: Swift::String? = nil) {
            self.filename = filename
            self.content = content
            self.contentId = contentId
        }
    }
}
