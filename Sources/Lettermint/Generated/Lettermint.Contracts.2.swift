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
public import JSON_Macros

extension Lettermint.API {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Send: Send.Interface, Sendable {
        public protocol Interface {
            var batch: Lettermint.API.Send.Batch { get }
            func create(_ headers: Lettermint.API.Send.Request.CreateHeaders, _ request: Lettermint.API.Send.Request.Create) async throws(Lettermint.Failure) -> Lettermint.API.Send.Reply.Create
        }
    }
}

extension Lettermint.API.Send: HTTP.Interface {}

extension Lettermint.API.Send.Create: HTTP.Operation {
    @HTTP.Route<Input>.Builder
    public static var route: HTTP.Route<Input> {
        .post
        "v1/send"
        HTTP.Header.record(Lettermint.API.Send.Request.CreateHeaders.self)
        HTTP.Body.json(Lettermint.API.Send.Request.Create.self)
    }
}

extension Lettermint.API.Send {
    public enum Request {}
}

extension Lettermint.API.Send.Request {
    public struct CreateHeaders: Hashable, Sendable, HTTP.Header.Record {
        public var idempotencyKey: String?

        public init(idempotencyKey: String? = nil) {
            self.idempotencyKey = idempotencyKey
        }

        public static var names: [String] { ["Idempotency-Key"] }
        public static var lists: [String] { [] }
        public static var prefixes: [String] { [] }

        public init(values: Values, prefixed: [String: [String: String]]) {
            self.init(idempotencyKey: values.idempotencyKey)
        }

        public var values: Values { .init(idempotencyKey: idempotencyKey) }

        public var prefixed: [String: [String: String]] { [:] }

        @Form(keys: .snake, arrays: .repeated)
        public struct Values: Hashable, Sendable, Form.Coded {
            @Named("Idempotency-Key")
            public var idempotencyKey: String?

            public init(idempotencyKey: String? = nil) {
                self.idempotencyKey = idempotencyKey
            }
        }
    }
}

extension Lettermint.API.Send.Request {
    @Coded(keys: .snake, nulls: .omitted)
    public struct Create: Hashable, Sendable, JSON.Coded {
        public var from: String
        public var to: [String]
        public var subject: String
        public var route: String?
        public var cc: [String]?
        public var bcc: [String]?
        public var replyTo: [String]?
        public var scheduledAt: String?
        public var sandboxResult: Lettermint.API.Send.Request.Create.SandboxResult?
        public var headers: [String: String]?
        public var metadata: [String: String]?
        public var tag: String?
        public var tags: [Lettermint.MessageTagInput]?
        public var settings: Lettermint.API.Send.Request.Create.Settings?
        public var html: String?
        public var text: String?
        public var attachments: [Lettermint.MessageAttachmentInput]?

        public init(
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
        ) {
            self.from = from
            self.to = to
            self.subject = subject
            self.route = route
            self.cc = cc
            self.bcc = bcc
            self.replyTo = replyTo
            self.scheduledAt = scheduledAt
            self.sandboxResult = sandboxResult
            self.headers = headers
            self.metadata = metadata
            self.tag = tag
            self.tags = tags
            self.settings = settings
            self.html = html
            self.text = text
            self.attachments = attachments
        }
    }
}

extension Lettermint.API.Send {
    public enum Reply {}
}

extension Lettermint.API.Send.Reply {
    public enum Create: Hashable, Sendable, JSON.Coded {
        indirect case pendingSendMailResponse(Lettermint.PendingSendMailResponse)
        indirect case scheduledSendMailResponse(Lettermint.ScheduledSendMailResponse)
        case other(JSON)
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
}

extension Lettermint.API.Send.Request.Create.Settings {
    public enum Tls: Hashable, Sendable, JSON.Coded, RawRepresentable {
        case opportunistic
        case enforced
        case other(String)
        public init(rawValue: String) {
            self =
                switch rawValue {
                case "opportunistic": .opportunistic
                case "enforced": .enforced
                default: .other(rawValue)
                }
        }
        public var rawValue: String {
            switch self {
            case .opportunistic: "opportunistic"
            case .enforced: "enforced"
            case .other(let value): value
            }
        }
    }
}

extension Lettermint.API.Send.Request.Create {
    public enum SandboxResult: Hashable, Sendable, JSON.Coded, RawRepresentable {
        case delivered
        case hardBounced
        case softBounced
        case deferred
        case failed
        case suppressed
        case spamComplaint
        case autoReplied
        case opened
        case clicked
        case unsubscribed
        case other(String)
        public init(rawValue: String) {
            self =
                switch rawValue {
                case "delivered": .delivered
                case "hard_bounced": .hardBounced
                case "soft_bounced": .softBounced
                case "deferred": .deferred
                case "failed": .failed
                case "suppressed": .suppressed
                case "spam_complaint": .spamComplaint
                case "auto_replied": .autoReplied
                case "opened": .opened
                case "clicked": .clicked
                case "unsubscribed": .unsubscribed
                default: .other(rawValue)
                }
        }
        public var rawValue: String {
            switch self {
            case .delivered: "delivered"
            case .hardBounced: "hard_bounced"
            case .softBounced: "soft_bounced"
            case .deferred: "deferred"
            case .failed: "failed"
            case .suppressed: "suppressed"
            case .spamComplaint: "spam_complaint"
            case .autoReplied: "auto_replied"
            case .opened: "opened"
            case .clicked: "clicked"
            case .unsubscribed: "unsubscribed"
            case .other(let value): value
            }
        }
    }
}

extension Lettermint.API.Send.Request.Create {
    @Coded(keys: .snake, nulls: .omitted)
    public struct Settings: Hashable, Sendable, JSON.Coded {
        public var trackOpens: Bool?
        public var trackClicks: Bool?
        public var tls: Lettermint.API.Send.Request.Create.Settings.Tls?

        public init(trackOpens: Bool? = nil, trackClicks: Bool? = nil, tls: Lettermint.API.Send.Request.Create.Settings.Tls? = nil) {
            self.trackOpens = trackOpens
            self.trackClicks = trackClicks
            self.tls = tls
        }
    }
}
