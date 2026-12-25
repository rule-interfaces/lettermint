public import HTTP
public import HTTP_Router_Interface
public import Interface

extension LettermintContracts {
    @Interface(.concrete, inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct API: API.Interface, Sendable {
        public protocol Interface {
            var send: LettermintContracts.API.Send { get }
            var ping: LettermintContracts.API.Ping { get }
        }
    }
}

extension LettermintContracts.API: HTTP.Interface {}
