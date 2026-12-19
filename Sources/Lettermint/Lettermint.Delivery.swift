public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Delivery: JSON.Coded, Hashable, Sendable {
        public var messageId: String?
        public var status: String?
        public var error: String?

        public init(messageId: String? = nil, status: String? = nil, error: String? = nil) {
            self.messageId = messageId
            self.status = status
            self.error = error
        }
    }
}
