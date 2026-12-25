#if Mail
    import Byte
    import IETF_RFC_5322
    import Email
    import Lettermint
    import Mail

    extension Lettermint {
        struct Letter {
            var from: String
            var to: [String]
            var subject: String
            var cc: [String]?
            var bcc: [String]?
            var replyTo: [String]?
            var headers: [String: String]?
            var html: String?
            var text: String?
        }
    }

    extension Lettermint.Letter {
        init(_ letter: Email) throws(Mail.Undelivered) {
            let text: String?
            let html: String?
            switch letter.body {
            case .text(let bytes, _):
                text = String(decoding: bytes, as: UTF8.self)
                html = nil

            case .html(let bytes, _):
                text = nil
                html = String(decoding: bytes, as: UTF8.self)

            case .multipart:
                guard let plain = letter.body.text(of: "plain") else { throw .unsupported(.attachments) }
                guard let markup = letter.body.text(of: "html") else { throw .unsupported(.attachments) }
                text = plain
                html = markup
            }
            var headers: [String: String] = [:]
            for header in letter.additionalHeaders {
                let name = header.name.description
                guard headers.updateValue(header.value.description, forKey: name) == nil else { throw .unsupported(.headers) }
            }
            guard let sender = letter.from.rfc5322 else { throw .unsupported(.from) }
            self.init(
                from: sender.description,
                to: letter.to.map(\.description),
                subject: letter.subject,
                cc: letter.cc.map { $0.map(\.description) },
                bcc: letter.bcc.map { $0.map(\.description) },
                replyTo: letter.replyTo.map { [$0.description] },
                headers: headers.isEmpty ? nil : headers,
                html: html,
                text: text
            )
        }
    }
#endif
