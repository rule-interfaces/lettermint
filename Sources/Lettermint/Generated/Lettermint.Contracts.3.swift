public import HTTP
public import HTTP_Router_Interface
public import HTTP_Router_Reply
import IETF_RFC_9110
public import Interface
public import Lettermint_Types

extension LettermintContracts.API {
    @Interface(.concrete, inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Ping: Ping.Interface, Sendable {
        public protocol Interface {
            func get() async throws(Lettermint.Failure) -> String
        }
    }
}

extension LettermintContracts.API.Ping: HTTP.Interface {}

extension LettermintContracts.API.Ping.Get: HTTP.Operation {
    @HTTP.Route<Input>.Builder
    public static var route: HTTP.Route<Input> {
        .get
        "v1/ping"
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.Text, Lettermint.Failure.Refusal> {
        .init(HTTP.Reply.Text(), or: Lettermint.Failure.refusal)
    }
}
