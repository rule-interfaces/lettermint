public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Lettermint {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct API: API.Interface, Sendable {
        public protocol Interface {
            var send: Lettermint.API.Send { get }
            var ping: Lettermint.API.Ping { get }
        }
    }
}

extension Lettermint.API: HTTP.Interface {}
