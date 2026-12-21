public import JSON
public import JSON_Macros

extension Lettermint.Failure {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Explanation: JSON.Coded, Hashable, Sendable {
        public var message: String?
        public var error: String?

        public init(message: String? = nil, error: String? = nil) {
            self.message = message
            self.error = error
        }
    }
}
