extension Lettermint.Path {
    public struct Send: Sendable {
        let contract: Lettermint.API
        public var batch: Lettermint.Path.Send.Batch { .init(contract: contract) }
        public func create(_ headers: Lettermint.API.Send.Request.CreateHeaders, _ request: Lettermint.API.Send.Request.Create) async throws(Lettermint.Failure) -> Lettermint.API.Send.Reply.Create {
            try await self.contract.send.create(headers, request)
        }

        public struct Batch: Sendable {
            let contract: Lettermint.API
            public func create(
                _ headers: Lettermint.API.Send.Batch.Request.CreateHeaders,
                _ request: [Lettermint.SendBatchMailItem]
            ) async throws(Lettermint.Failure) -> [Lettermint.API.Send.Batch.Reply.Create] { try await self.contract.send.batch.create(headers, request) }
        }
    }
}
