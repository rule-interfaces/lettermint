public import Lettermint_Types

extension Lettermint.Path.Send {
    public struct Batch: Sendable {
        package let contract: LettermintContracts.API
    }
}

extension Lettermint.Path.Send {
    public var batch: Lettermint.Path.Send.Batch { .init(contract: contract) }
}

extension Lettermint.Path.Send.Batch {
    public func create(
        _ headers: LettermintContracts.API.Send.Batch.Request.CreateHeaders,
        _ request: [Lettermint.SendBatchMailItem]
    ) async throws(Lettermint.Failure) -> [LettermintContracts.API.Send.Batch.Reply.Create] {
        try await self.contract.send.batch.create(headers, request)
    }
}
