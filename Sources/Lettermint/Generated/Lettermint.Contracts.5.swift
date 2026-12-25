extension Lettermint {
    public struct Path: Sendable {
        let contract: Lettermint.API
        public var send: Lettermint.Path.Send { .init(contract: contract) }
        public var ping: Lettermint.Path.Ping { .init(contract: contract) }

        public init(_ api: Lettermint.API) { contract = api }
    }
}
