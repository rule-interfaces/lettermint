public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    public struct PendingSendMailResponse: Hashable, Sendable, JSON.Coded {
        public var messageId: String
        public let status: Lettermint.PendingSendMailResponse.Status
        public var sandbox: Bool?
        public var sandboxResult: Lettermint.PendingSendMailResponse.SandboxResult?

        public init(messageId: String, sandbox: Bool? = nil, sandboxResult: Lettermint.PendingSendMailResponse.SandboxResult? = nil) {
            self.messageId = messageId
            self.sandbox = sandbox
            self.sandboxResult = sandboxResult
            self.status = .pending
        }

        private init(messageId: String, status: Lettermint.PendingSendMailResponse.Status, sandbox: Bool?, sandboxResult: Lettermint.PendingSendMailResponse.SandboxResult?) {
            self.messageId = messageId
            self.status = status
            self.sandbox = sandbox
            self.sandboxResult = sandboxResult
        }
    }
}

extension Lettermint.PendingSendMailResponse.Status {
    public var description: String { rawValue }
}

extension Lettermint.PendingSendMailResponse.SandboxResult {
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

extension Lettermint.PendingSendMailResponse {
    public enum Status: String, Hashable, Sendable, JSON.Coded, CustomStringConvertible {
        case pending
    }
}

extension Lettermint.PendingSendMailResponse {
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
