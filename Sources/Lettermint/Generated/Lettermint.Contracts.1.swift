import Coder_Macros
public import Form
public import Form_Macros
public import HTTP
public import HTTP_Router
public import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110
public import Interface
public import JSON
public import Lettermint_Types

extension LettermintContracts.API.Send {
    @Interface(.concrete, inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Batch: Batch.Interface, Sendable {
        public protocol Interface {
            func create(
                _ headers: LettermintContracts.API.Send.Batch.Request.CreateHeaders,
                _ request: [Lettermint.SendBatchMailItem]
            ) async throws(Lettermint.Failure) -> [LettermintContracts.API.Send.Batch.Reply.Create]
        }
    }
}

extension LettermintContracts.API.Send.Batch: HTTP.Interface {}

extension LettermintContracts.API.Send.Batch.Create: HTTP.Operation {
    @HTTP.Route<Input>.Builder
    public static var route: HTTP.Route<Input> {
        .post
        "v1/send/batch"
        HTTP.Header.record(LettermintContracts.API.Send.Batch.Request.CreateHeaders.self)
        HTTP.Body.json([Lettermint.SendBatchMailItem].self)
    }
}

extension LettermintContracts.API.Send.Batch {
    public enum Request {}
}

extension LettermintContracts.API.Send.Batch.Request {
    public struct CreateHeaders: Hashable, Sendable, HTTP.Header.Record {
        public var idempotencyKey: String?

        public init(idempotencyKey: String? = nil) {
            self.idempotencyKey = idempotencyKey
        }
    }
}

extension LettermintContracts.API.Send.Batch {
    public enum Reply {}
}

extension LettermintContracts.API.Send.Batch.Reply {
    public enum Create: Hashable, Sendable, JSON.Coded {
        indirect case pendingSendMailResponse(Lettermint.PendingSendMailResponse)
        indirect case scheduledSendMailResponse(Lettermint.ScheduledSendMailResponse)
        case other(JSON)
    }
}

extension LettermintContracts.API.Send.Batch.Request.CreateHeaders {
    public static var names: [String] { ["Idempotency-Key"] }
    public static var lists: [String] { [] }
    public static var prefixes: [String] { [] }

    public init(values: Values, prefixed: [String: [String: String]]) {
        self.init(idempotencyKey: values.idempotencyKey)
    }

    public var values: Values { .init(idempotencyKey: idempotencyKey) }

    public var prefixed: [String: [String: String]] { [:] }
}

extension LettermintContracts.API.Send.Batch.Request.CreateHeaders {
    @Form(keys: .snake, arrays: .repeated)
    public struct Values: Hashable, Sendable, Form.Coded {
        @Named("Idempotency-Key")
        public var idempotencyKey: String?

        public init(idempotencyKey: String? = nil) {
            self.idempotencyKey = idempotencyKey
        }
    }
}

extension LettermintContracts.API.Send.Batch.Reply.Create {
    public static var coder: Lettermint.Alternatives<Self> {
        .init(
            read: { (json: JSON) throws(JSON.Error) in
                if json.isObject && json["status"] == .string("scheduled") { return .scheduledSendMailResponse(try Lettermint.ScheduledSendMailResponse.coder.parse(json: json)) }
                if json.isObject && json["status"] == .string("pending") { return .pendingSendMailResponse(try Lettermint.PendingSendMailResponse.coder.parse(json: json)) }
                return .other(json)
            },
            write: { (value: Self) throws(JSON.Error) in
                switch value {
                case .pendingSendMailResponse(let value): try Lettermint.PendingSendMailResponse.coder.json(value)
                case .scheduledSendMailResponse(let value): try Lettermint.ScheduledSendMailResponse.coder.json(value)
                case .other(let value): value
                }
            }
        )
    }
}
