#if Mail
    import Byte
    import IETF_RFC_5322
    public import Email
    public import Lettermint
    public import Mail

    extension Lettermint.Message {
        public init(_ letter: Email) throws(Mail.Undelivered) {
            let text: String?
            let html: String?
            switch letter.body {
            case .text(let bytes, _):
                text = String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
                html = nil

            case .html(let bytes, _):
                text = nil
                html = String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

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
            let sender: IETF.RFC.`5322`.Mailbox
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                sender = try IETF.RFC.`5322`.Mailbox(letter.from.description)
            } catch {
                throw .unsupported(.from)
            }
            self.init(
                from: sender,
                to: letter.to.map(\.description),
                cc: letter.cc.map { $0.map(\.description) },
                bcc: letter.bcc.map { $0.map(\.description) },
                replyTo: letter.replyTo.map { [$0.description] },
                subject: letter.subject,
                text: text,
                html: html,
                headers: headers.isEmpty ? nil : headers
            )
        }
    }
#endif
