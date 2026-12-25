public import Lettermint_Types

extension Lettermint.Path {
    public struct Ping: Sendable {
        let contract: LettermintContracts.API
    }
}

extension Lettermint.Path.Ping {
    public func get() async throws(Lettermint.Failure) -> String { try await self.contract.ping.get() }
}
