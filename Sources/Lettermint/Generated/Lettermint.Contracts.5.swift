public import Lettermint_Types

extension Lettermint {
    public struct Path: Sendable {
        package let contract: LettermintContracts.API

        public init(_ api: LettermintContracts.API) { contract = api }
    }
}
