#if Mail
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    import Lettermint
    import Lettermint_HTTP_Client
    import Mail

    extension Mail.Undelivered {
        init(_ failure: Lettermint.Failure) {
            switch failure {
            case .refused(let status, let reason):
                guard status.isClientError, status.code != 429 else {
                    self = .unavailable
                    return
                }
                let answer = "Lettermint answered \(status.code)"
                self = .refused(reason: Self.reason(reason).map { "\(answer): \($0)" } ?? answer)

            case .unreachable, .unreadable:
                self = .unavailable
            }
        }

        static func reason(_ text: String?) -> String? {
            guard let text else { return nil }
            let words = text.split(whereSeparator: \.isWhitespace).filter { !$0.contains("@") }
            return words.isEmpty ? nil : words.joined(separator: " ")
        }
    }
#endif
