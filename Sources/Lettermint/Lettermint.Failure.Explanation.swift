public import JSON
public import JSON_Macros

extension Lettermint.Failure {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Explanation: JSON.Coded, Hashable, Sendable {
        public var message: String?
        public var error: JSON?

        public init(message: String? = nil, error: JSON? = nil) {
            self.message = message
            self.error = error
        }
    }
}

extension Lettermint.Failure.Explanation {
    public var reason: String? {
        if let message { return message }
        guard let error else { return nil }
        return Self.text(error.isObject ? error["message"] : error)
    }

    private static func text(_ json: JSON) -> String? {
        do throws(JSON.Error) {
            return try String.coder.parse(json: json)
        } catch {
            return nil
        }
    }
}
