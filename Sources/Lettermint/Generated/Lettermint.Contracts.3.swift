public import HTTP
public import HTTP_Router_Interface
public import HTTP_Router_Reply
import IETF_RFC_9110
public import Interface

extension Lettermint.API {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Ping: Ping.Interface, Sendable {
        public protocol Interface {
            func get() async throws(Lettermint.Failure) -> String
        }
    }
}

extension Lettermint.API.Ping: HTTP.Interface {}

extension Lettermint.API.Ping.Get: HTTP.Operation {
    @HTTP.Route<Input>.Builder
    public static var route: HTTP.Route<Input> {
        .get
        "v1/ping"
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.Text, Lettermint.Failure.Refusal> {
        .init(HTTP.Reply.Text(), or: Lettermint.Failure.refusal)
    }
}
