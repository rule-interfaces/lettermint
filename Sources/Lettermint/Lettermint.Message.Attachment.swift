public import JSON
public import JSON_Macros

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
