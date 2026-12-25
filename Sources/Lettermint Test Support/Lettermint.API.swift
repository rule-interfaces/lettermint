public import Interface_Test_Support
public import Lettermint

extension Lettermint.API {
    public static func holding(
        _ sent: Interface::Interface.Recording<Lettermint.API.Send.Request.Create>,
        batched: Interface::Interface.Recording<Lettermint.SendBatchMailItem> = .init()
    ) -> Self {
        Self(
            send: Lettermint.API.Send(
                create: { input throws(Lettermint.Failure) in
                    guard !input.request.to.isEmpty, input.request.text != nil || input.request.html != nil else {
                        throw .refused(.unprocessableContent, reason: nil)
                    }
                    sent.record(input.request)
                    return .pendingSendMailResponse(.init(messageId: "held", status: "pending"))
                },
                batch: Lettermint.API.Send.Batch(create: { input throws(Lettermint.Failure) in
                    guard input.request.count <= 500 else { throw .refused(.unprocessableContent, reason: nil) }
                    for message in input.request { batched.record(message) }
                    return input.request.map { _ in .pendingSendMailResponse(.init(messageId: "held", status: "pending")) }
                })
            ),
            ping: Lettermint.API.Ping(get: { _ throws(Lettermint.Failure) in "pong" })
        )
    }

    public static func served(_ api: Lettermint.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
