extension Lettermint.Path {
    public struct Ping: Sendable {
        let contract: Lettermint.API
        public func get() async throws(Lettermint.Failure) -> String { try await self.contract.ping.get() }
    }
}
