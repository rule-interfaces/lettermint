#if Mail
    import Email
    import IETF_RFC_5322
    import Lettermint_Sender
    import Testing

    @Suite
    struct `Lettermint.API.Send.Request.Create Tests` {}

    extension `Lettermint.API.Send.Request.Create Tests` {
        @Test
        func `an HTML letter carries no text`() throws {
            let letter = try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                html: "<p>Hello.</p>",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
            let message = try Lettermint.API.Send.Request.Create(letter)
            #expect(message.text == nil)
            #expect(message.html == "<p>Hello.</p>")
        }

        @Test
        func `cc, bcc, reply-to and headers reach the message`() throws {
            let letter = try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                replyTo: Email.Address("help@example.com"),
                cc: [Email.Address("cc@example.com")],
                bcc: [Email.Address("bcc@example.com")],
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200),
                subject: "Code: 1234",
                body: .text("Hello."),
                additionalHeaders: [IETF.RFC.`5322`.Header("X-Topic: login")]
            )
            let message = try Lettermint.API.Send.Request.Create(letter)
            #expect(message.cc == ["cc@example.com"])
            #expect(message.bcc == ["bcc@example.com"])
            #expect(message.replyTo == ["help@example.com"])
            #expect(message.headers == ["X-Topic": "login"])
        }

        @Test
        func `a text and an HTML body travel together`() throws {
            let letter = try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                text: "Hello.",
                html: "<p>Hello.</p>",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
            let message = try Lettermint.API.Send.Request.Create(letter)
            #expect(message.text == "Hello.")
            #expect(message.html == "<p>Hello.</p>")
        }

        @Test
        func `a letter alone and a letter in a batch carry the same fields`() throws {
            let original = try letter()
            let single = try Lettermint.API.Send.Request.Create(original)
            let item = try Lettermint.SendBatchMailItem(original)
            #expect([single.from, single.subject, single.text] == [item.from, item.subject, item.text])
            #expect(single.to == item.to)
        }
    }
#endif
