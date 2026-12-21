public import ISO_9945_Kernel_File
public import JSON
import JSON_ISO_9945
public import JSON_Macros

extension Lettermint.Message {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Attachment: JSON.Coded, Hashable, Sendable {
        public var filename: ISO.`9945`.Filename
        // swift-linter:disable:next raw concept
        // REASON: Lettermint takes the content of an attachment as Base64 text.
        public var content: Swift::String
        // swift-linter:disable:next compound identifier
        // REASON: Lettermint names this field `content_id`, and the snake-case keys of `@Coded` derive that wire key from this name.
        public var contentId: Swift::String?

        public init(filename: ISO.`9945`.Filename, content: Swift::String, contentId: Swift::String? = nil) {
            self.filename = filename
            self.content = content
            self.contentId = contentId
        }
    }
}
