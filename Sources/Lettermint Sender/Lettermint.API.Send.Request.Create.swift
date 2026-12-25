#if Mail
    public import Email
    public import Lettermint
    public import Mail

    extension Lettermint.API.Send.Request.Create {
        public init(_ letter: Email) throws(Mail.Undelivered) {
            let fields = try Lettermint.Letter(letter)
            self.init(
                from: fields.from,
                to: fields.to,
                subject: fields.subject,
                cc: fields.cc,
                bcc: fields.bcc,
                replyTo: fields.replyTo,
                headers: fields.headers,
                html: fields.html,
                text: fields.text
            )
        }
    }
#endif
