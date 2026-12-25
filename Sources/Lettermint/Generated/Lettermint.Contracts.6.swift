public import Lettermint_Types

extension Lettermint.Path {
    public struct Send: Sendable {
        let contract: LettermintContracts.API
    }
}

extension Lettermint.Path.Send {
    public var batch: Lettermint.Path.Send.Batch { .init(contract: contract) }

    public func create(
        _ headers: LettermintContracts.API.Send.Request.CreateHeaders,
        _ request: LettermintContracts.API.Send.Request.Create
    ) async throws(Lettermint.Failure) -> LettermintContracts.API.Send.Reply.Create {
        try await self.contract.send.create(headers, request)
    }
}
