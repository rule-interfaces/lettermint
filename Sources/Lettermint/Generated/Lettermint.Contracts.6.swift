public import Lettermint_Types

extension Lettermint.Path {
    public struct Send: Sendable {
        package let contract: LettermintContracts.API
    }
}

extension Lettermint.Path {
    public var send: Lettermint.Path.Send { .init(contract: contract) }
}

extension Lettermint.Path.Send {
    public func create(
        _ headers: LettermintContracts.API.Send.Request.CreateHeaders,
        _ request: LettermintContracts.API.Send.Request.Create
    ) async throws(Lettermint.Failure) -> LettermintContracts.API.Send.Reply.Create {
        try await self.contract.send.create(headers, request)
    }
}
