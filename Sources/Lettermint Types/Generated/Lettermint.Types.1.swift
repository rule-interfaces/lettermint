public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    public struct SendBatchMailItem: Hashable, Sendable, JSON.Coded {
        public var from: String
        public var to: [String]
        public var subject: String
        public var route: String?
        public var cc: [String]?
        public var bcc: [String]?
        public var replyTo: [String]?
        public var scheduledAt: String?
        public var sandboxResult: Lettermint.SendBatchMailItem.SandboxResult?
        public var headers: [String: String]?
        public var metadata: [String: String]?
        public var tag: String?
        public var tags: [Lettermint.MessageTagInput]?
        public var settings: Lettermint.SendBatchMailItem.Settings?
        public var html: String?
        public var text: String?
        public var attachments: [Lettermint.MessageAttachmentInput]?
        public var idempotencyKey: String?

        public init(
            from: String,
            to: [String],
            subject: String,
            route: String? = nil,
            cc: [String]? = nil,
            bcc: [String]? = nil,
            replyTo: [String]? = nil,
            scheduledAt: String? = nil,
            sandboxResult: Lettermint.SendBatchMailItem.SandboxResult? = nil,
            headers: [String: String]? = nil,
            metadata: [String: String]? = nil,
            tag: String? = nil,
            tags: [Lettermint.MessageTagInput]? = nil,
            settings: Lettermint.SendBatchMailItem.Settings? = nil,
            html: String? = nil,
            text: String? = nil,
            attachments: [Lettermint.MessageAttachmentInput]? = nil,
            idempotencyKey: String? = nil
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
            self.idempotencyKey = idempotencyKey
        }
    }
}

extension Lettermint.SendBatchMailItem.SandboxResult {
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

    public var rawValue: String { description }

    public var description: String {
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

extension Lettermint.SendBatchMailItem.Settings.Tls {
    public init(rawValue: String) {
        self =
            switch rawValue {
            case "opportunistic": .opportunistic
            case "enforced": .enforced
            default: .other(rawValue)
            }
    }

    public var rawValue: String { description }

    public var description: String {
        switch self {
        case .opportunistic: "opportunistic"
        case .enforced: "enforced"
        case .other(let value): value
        }
    }
}

extension Lettermint.SendBatchMailItem.Settings {
    public enum Tls: Hashable, Sendable, JSON.Coded, RawRepresentable, CustomStringConvertible {
        case opportunistic
        case enforced
        case other(String)
    }
}

extension Lettermint.SendBatchMailItem {
    public enum SandboxResult: Hashable, Sendable, JSON.Coded, RawRepresentable, CustomStringConvertible {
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
    }
}

extension Lettermint.SendBatchMailItem {
    @Coded(keys: .snake, nulls: .omitted)
    public struct Settings: Hashable, Sendable, JSON.Coded {
        public var trackOpens: Bool?
        public var trackClicks: Bool?
        public var tls: Lettermint.SendBatchMailItem.Settings.Tls?

        public init(trackOpens: Bool? = nil, trackClicks: Bool? = nil, tls: Lettermint.SendBatchMailItem.Settings.Tls? = nil) {
            self.trackOpens = trackOpens
            self.trackClicks = trackClicks
            self.tls = tls
        }
    }
}
