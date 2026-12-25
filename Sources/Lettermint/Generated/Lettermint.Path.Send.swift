extension Lettermint.Path {
    public struct Send: Sendable {
        let contract: Lettermint.API
        public var batch: Lettermint.Path.Send.Batch { .init(contract: contract) }
        public func create(
            from: String,
            to: [String],
            subject: String,
            route: String? = nil,
            cc: [String]? = nil,
            bcc: [String]? = nil,
            replyTo: [String]? = nil,
            scheduledAt: String? = nil,
            sandboxResult: Lettermint.API.Send.Request.Create.SandboxResult? = nil,
            headers: [String: String]? = nil,
            metadata: [String: String]? = nil,
            tag: String? = nil,
            tags: [Lettermint.MessageTagInput]? = nil,
            settings: Lettermint.API.Send.Request.Create.Settings? = nil,
            html: String? = nil,
            text: String? = nil,
            attachments: [Lettermint.MessageAttachmentInput]? = nil
        ) async throws(Lettermint.Failure) -> Lettermint.API.Send.Reply.Create {
            try await self.contract.send.create(
                Lettermint.API.Send.Request.Create(
                    from: from,
                    to: to,
                    subject: subject,
                    route: route,
                    cc: cc,
                    bcc: bcc,
                    replyTo: replyTo,
                    scheduledAt: scheduledAt,
                    sandboxResult: sandboxResult,
                    headers: headers,
                    metadata: metadata,
                    tag: tag,
                    tags: tags,
                    settings: settings,
                    html: html,
                    text: text,
                    attachments: attachments
                )
            )
        }

        public struct Batch: Sendable {
            let contract: Lettermint.API
            public func create(_ request: [Lettermint.SendBatchMailItem]) async throws(Lettermint.Failure) -> [Lettermint.API.Send.Batch.Reply.Create] {
                try await self.contract.send.batch.create(request)
            }
        }
    }
}
