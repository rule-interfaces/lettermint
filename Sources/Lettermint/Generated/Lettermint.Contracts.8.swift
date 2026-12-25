public import Lettermint_Types

extension Lettermint.Path {
    public struct Ping: Sendable {
        package let contract: LettermintContracts.API
    }
}

extension Lettermint.Path {
    public var ping: Lettermint.Path.Ping { .init(contract: contract) }
}

extension Lettermint.Path.Ping {
    public func get() async throws(Lettermint.Failure) -> String { try await self.contract.ping.get() }
}
