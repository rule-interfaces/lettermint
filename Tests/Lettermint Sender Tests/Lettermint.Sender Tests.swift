#if Mail
    import Byte
    import Email
    import HTTP
    import HTTP_Client
    import HTTP_Router
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Lettermint_Sender
    import Lettermint_Test_Support
    import Mail
    import Synchronization
    import Testing

    @Suite
    struct `Lettermint.Sender Tests` {
        static func letter() throws -> Email {
            try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                text: "Hello.",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
        }

        final class Seen: Sendable {
            // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
            let requests = Mutex<[IETF.RFC.`9110`.Message.Request<[Byte]>]>([])
        }

        static func answering(_ code: Int, into seen: Seen) -> HTTP.Client {
            HTTP.Client { request throws(HTTP.Client.Error) in
                seen.requests.withLock { $0.append(request) }
                let body = Array(#"{"message_id":"a","status":"pending"}"#.utf8.map(Byte.init(bitPattern:)))
                return IETF.RFC.`9110`.Message.Response(status: .init(code), headers: [], content: body)
            }
        }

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

        static func replying(_ code: Int, _ json: String) -> HTTP.Client {
            HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .init(code), headers: [], content: Array(json.utf8.map(Byte.init(bitPattern:))))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a refusal that names only an error gives it as the reason`() async throws {
            let sender = Mail.Sender.lettermint(token: "secret", client: Self.replying(422, #"{"error":"no sender"}"#))
            await #expect(throws: Mail.Undelivered.refused(reason: "Lettermint answered 422: no sender")) {
                try await sender.send(Self.letter())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a token no header can carry leaves every letter unavailable`() async throws {
            let sender = Mail.Sender.lettermint(token: "two\nlines", client: Self.replying(202, "{}"))
            await #expect(throws: Mail.Undelivered.unavailable) { try await sender.send(Self.letter()) }
            let results = try await sender.send([Self.letter()])
            guard case .failure(.unavailable) = results.first else {
                Issue.record("the batch did not fail as unavailable")
                return
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a client that cannot reach Lettermint leaves the letter unavailable`() async throws {
            let client = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }
            await #expect(throws: Mail.Undelivered.unavailable) {
                try await Mail.Sender.lettermint(token: "secret", client: client).send(Self.letter())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an accepted batch whose answer does not read leaves each letter unavailable`() async throws {
            let sender = Mail.Sender.lettermint(token: "secret", client: Self.replying(202, "not JSON"))
            let results = try await sender.send([Self.letter()])
            guard case .failure(.unavailable) = results.first else {
                Issue.record("the batch did not fail as unavailable")
                return
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a text letter is posted as JSON to Lettermint with the token`() async throws {
            let seen = Seen()
            try await Mail.Sender.lettermint(token: "secret", client: Self.answering(202, into: seen)).send(Self.letter())
            let request = try #require(seen.requests.withLock { $0.first })
            #expect(request.method == .post)
            #expect(request.headers.contains { $0.name.description.lowercased() == "x-lettermint-token" && $0.value.description == "secret" })
            let body = String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
            #expect(body == #"{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","text":"Hello."}"#)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an answer outside 2xx leaves the letter undelivered`() async throws {
            let seen = Seen()
            await #expect(throws: Mail.Undelivered.refused(reason: "Lettermint answered 422")) {
                try await Mail.Sender.lettermint(token: "secret", client: Self.answering(422, into: seen)).send(Self.letter())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a served refusal carries Lettermint's reason without the recipient's address`() async throws {
            let sender = Mail.Sender.lettermint(
                Lettermint.API(sending: { _ in
                    let body = #"{"message":"The recipient person@example.com is not a member of your unverified team."}"#
                    return HTTP.Router.Response(status: .forbidden, headers: [], content: body.utf8.map(Byte.init(bitPattern:)))
                })
            )
            await #expect(
                throws: Mail.Undelivered.refused(reason: "Lettermint answered 403: The recipient is not a member of your unverified team.")
            ) {
                try await sender.send(Self.letter())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a refusal reads Lettermint's message beside its other fields`() async throws {
            let client = HTTP.Client { _ throws(HTTP.Client.Error) in
                let body = #"{"message":"The to.0 field must be a valid email address.","errors":{"to.0":["invalid"]}}"#
                return IETF.RFC.`9110`.Message.Response(status: .init(422), headers: [], content: Array(body.utf8.map(Byte.init(bitPattern:))))
            }
            await #expect(throws: Mail.Undelivered.refused(reason: "Lettermint answered 422: The to.0 field must be a valid email address.")) {
                try await Mail.Sender.lettermint(token: "secret", client: client).send(Self.letter())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a refusal whose body does not read keeps the status code alone`() async throws {
            let client = HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .init(422), headers: [], content: Array("<html>".utf8.map(Byte.init(bitPattern:))))
            }
            await #expect(throws: Mail.Undelivered.refused(reason: "Lettermint answered 422")) {
                try await Mail.Sender.lettermint(token: "secret", client: client).send(Self.letter())
            }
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

        @Test(.timeLimit(.minutes(1)))
        func `a batch is one call and answers one result per letter`() async throws {
            let seen = Seen()
            let sender = Mail.Sender.lettermint(
                token: "secret",
                client: HTTP.Client { request throws(HTTP.Client.Error) in
                    seen.requests.withLock { $0.append(request) }
                    let body = Array(#"[{"message_id":"a","status":"pending"},{"error":"no"}]"#.utf8.map(Byte.init(bitPattern:)))
                    return IETF.RFC.`9110`.Message.Response(status: .init(202), headers: [], content: body)
                }
            )
            let results = try await sender.send([Self.letter(), Self.letter()])
            #expect(seen.requests.withLock { $0.count } == 1)
            #expect(seen.requests.withLock { $0.first.map { String(describing: $0.target).contains("v1/send/batch") } } == true)
            #expect(results.count == 2)
            var succeeded: [Bool] = []
            for result in results {
                switch result {
                case .success: succeeded.append(true)
                case .failure: succeeded.append(false)
                }
            }
            #expect(succeeded == [true, false])
        }

        @Test(.timeLimit(.minutes(1)))
        func `a letter alone and a letter in a batch carry the same fields`() throws {
            let letter = try Self.letter()
            let single = try Lettermint.API.Send.Request.Create(letter)
            let item = try Lettermint.SendBatchMailItem(letter)
            #expect([single.from, single.subject, single.text] == [item.from, item.subject, item.text])
            #expect(single.to == item.to)
        }
    }
#endif
