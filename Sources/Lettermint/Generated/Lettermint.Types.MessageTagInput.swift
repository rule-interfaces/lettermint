public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    public struct MessageTagInput: Hashable, Sendable, JSON.Coded {
        public var name: String
        public var value: String

        public init(name: String, value: String) {
            self.name = name
            self.value = value
        }
    }
}
