public import Lettermint_Types

extension Lettermint {
    public struct Path: Sendable {
        let contract: LettermintContracts.API

        public init(_ api: LettermintContracts.API) { contract = api }
    }
}

extension Lettermint.Path {
    public var send: Lettermint.Path.Send { .init(contract: contract) }

    public var ping: Lettermint.Path.Ping { .init(contract: contract) }
}
