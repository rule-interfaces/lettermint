import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_4648
import IETF_RFC_5322
import IETF_RFC_9110
import Interface
import Interface_Test_Support
import Lettermint
import Lettermint_Test_Support
import Testing

extension Lettermint.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct Integration {}
    }
}

extension Lettermint.API.Test.Unit {
    static let message = Lettermint.API.Send.Request.Create(from: "sender@example.com", to: ["person@example.com"], subject: "Code: 1234", replyTo: ["help@example.com"], text: "Hello.")

    @Test
    func `a send is printed as a POST of the message as JSON`() throws {
        let request = try Lettermint.API.router.request(for: .send(.create(.init(), Self.message)))

        #expect(request.method == .post)
        #expect(request.target.reference == "/v1/send")
        #expect(try Lettermint.API.Laws.reads(.send(.create(.init(), Self.message))))
        #expect(
            Swift::String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","reply_to":["help@example.com"],"text":"Hello."}"#
        )
    }

    @Test
    func `an attachment is printed as its file name and the Base64 text of its content`() throws {
        var message = Self.message
        message.attachments = [Lettermint.MessageAttachmentInput(filename: "note.txt", content: .init(bytes: "fo".utf8.map(Byte.init(bitPattern:))))]
        let request = try Lettermint.API.router.request(for: .send(.create(.init(), message)))

        #expect(try Lettermint.API.Laws.reads(.send(.create(.init(), message))))
        #expect(
            Swift::String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","reply_to":["help@example.com"],"text":"Hello.","attachments":[{"filename":"note.txt","content":"Zm8="}]}"#
        )
    }

    @Test
    func `a batch carries the Base64 text of an attachment's bytes`() throws {
        let item = Lettermint.SendBatchMailItem(
            from: "sender@example.com",
            to: ["person@example.com"],
            subject: "Code: 1234",
            attachments: [Lettermint.MessageAttachmentInput(filename: "note.txt", content: .init(bytes: "fo".utf8.map(Byte.init(bitPattern:))))]
        )
        let request = try Lettermint.API.router.request(for: .send(.batch(.create(.init(), [item]))))

        #expect(request.target.reference == "/v1/send/batch")
        #expect(
            Swift::String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"[{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","attachments":[{"filename":"note.txt","content":"Zm8="}]}]"#
        )
    }

    @Test(.timeLimit(.minutes(1)))
    func `a refusal is the status Lettermint answered`() async {
        let lettermint = Lettermint.API(sending: { _ in HTTP.Router.Response(status: .unprocessableContent) })

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent, reason: nil)) { _ = try await lettermint.send.create(.init(), Self.message) }
    }
}

extension Lettermint.API.Test.Integration {
    static let message = Lettermint.API.Test.Unit.message

    @Test(.timeLimit(.minutes(1)))
    func `the root built over the served fake keeps each message it was sent`() async throws {
        let sent = Interface::Interface.Recording<Lettermint.API.Send.Request.Create>()
        let lettermint = Lettermint.API(sending: Lettermint.API.served(.holding(sent)))

        _ = try await lettermint.send.create(.init(), Self.message)

        #expect(sent.calls == [Self.message])
    }

    @Test
    func `the served router reads a batch and keeps each message of it`() async throws {
        let batched = Interface::Interface.Recording<Lettermint.SendBatchMailItem>()
        let lettermint = Lettermint.API(sending: Lettermint.API.served(.holding(Interface::Interface.Recording(), batched: batched)))
        let item = Lettermint.SendBatchMailItem(from: "sender@example.com", to: ["person@example.com"], subject: "Code: 1234", text: "Hello.")

        _ = try await lettermint.send.batch.create(.init(), [item])

        #expect(batched.calls == [item])
    }

    @Test(.timeLimit(.minutes(1)))
    func `the fake refuses a message without a recipient and keeps nothing`() async {
        let sent = Interface::Interface.Recording<Lettermint.API.Send.Request.Create>()
        let lettermint = Lettermint.API(sending: Lettermint.API.served(.holding(sent)))

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent, reason: nil)) {
            _ = try await lettermint.send.create(.init(), Lettermint.API.Send.Request.Create(from: "sender@example.com", to: [], subject: "Code: 1234", text: "Hello."))
        }
        #expect(sent.isEmpty)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a message sent through the answer ends as the implementation called directly`() async {
        let lettermint = Lettermint.API.holding(Interface::Interface.Recording())

        #expect(await Lettermint.API.Laws.answers(Self.message, as: lettermint))
        #expect(await Lettermint.API.Laws.answers(Lettermint.API.Send.Request.Create(from: "sender@example.com", to: ["person@example.com"], subject: "Empty"), as: lettermint))
    }

    @Test(.timeLimit(.minutes(1)))
    func `the recording double of the root records each call as the root's call`() async throws {
        let recording = Interface::Interface.Recording<Lettermint.API.Call>()
        let lettermint = Lettermint.API(answering: Interface::Interface.Recorded(Lettermint.API.holding(Interface::Interface.Recording()), in: recording))

        _ = try await lettermint.send.create(.init(), Self.message)

        #expect(recording.calls == [.send(.create(.init(), Self.message))])
    }
}

extension Lettermint.API.Test.Unit {
    @Test(
        .timeLimit(.minutes(1)),
        arguments: [
            (status: "pending", body: #"{"message_id":"a","status":"pending"}"#),
            (status: "scheduled", body: #"{"message_id":"b","status":"scheduled","scheduled_at":"2026-12-26T09:00:00Z"}"#),
        ]
    )
    func `an accepted send outside Sandbox reads as the message it names`(status: String, body: String) async throws {
        let lettermint = Lettermint.API(sending: { _ in
            HTTP.Router.Response(status: .accepted, headers: [], content: body.utf8.map(Byte.init(bitPattern:)))
        })

        switch try await lettermint.send.create(.init(), Self.message) {
        case .pendingSendMailResponse(let reply): #expect("\(reply.status)" == status)
        case .scheduledSendMailResponse(let reply): #expect("\(reply.status)" == status)
        case .other: Issue.record("the reply was not read")
        }
    }

    @Test(
        .timeLimit(.minutes(1)),
        arguments: [
            #"{"message":"no sender"}"#,
            #"{"error":{"code":"VALIDATION_ERROR","message":"no sender"}}"#,
            #"{"error":"no sender"}"#,
        ]
    )
    func `each shape of error gives its words as the reason`(body: String) async {
        let lettermint = Lettermint.API(sending: { _ in
            HTTP.Router.Response(status: .unprocessableContent, headers: [], content: body.utf8.map(Byte.init(bitPattern:)))
        })

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent, reason: "no sender")) {
            try await lettermint.send.create(.init(), Self.message)
        }
    }

    @Test
    func `a refusal is written with its reason as Lettermint's message`() throws {
        var response = HTTP.Router.Response(status: .ok, headers: [], content: nil)
        try Lettermint.Failure.refusal.serialize(.refused(.unprocessableContent, reason: "no sender"), into: &response)

        #expect(response.status == .unprocessableContent)
        #expect(Swift::String(decoding: (response.content ?? []).map(\.bitPattern), as: UTF8.self) == #"{"message":"no sender"}"#)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a ping is a GET below the version's path`() async throws {
        let request = try Lettermint.API.router.request(for: .ping(.get(.init())))

        #expect(request.method == .get)
        #expect(request.target.reference == "/v1/ping")
    }
}
