import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_4648
import IETF_RFC_5322
import IETF_RFC_9110
import ISO_9945_Kernel_File
import Interface
import Interface_Test_Support
import Lettermint
import Lettermint_Test_Support
import Testing

private let sender: IETF.RFC.`5322`.Mailbox = {
    do throws(IETF.RFC.`5322`.Mailbox.Error) { return try IETF.RFC.`5322`.Mailbox("sender@example.com") } catch { fatalError("\(error)") }
}()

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
    static let message = Lettermint.Message(from: sender, to: ["person@example.com"], replyTo: ["help@example.com"], subject: "Code: 1234", text: "Hello.")

    @Test
    func `a send is printed as a POST of the message as JSON`() throws {
        let request = try Lettermint.API.router.request(for: .send(Self.message))

        #expect(request.method == .post)
        #expect(request.target.reference == "/v1/send")
        #expect(try Lettermint.API.Laws.reads(.send(Self.message)))
        #expect(
            Swift::String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"{"from":"sender@example.com","to":["person@example.com"],"reply_to":["help@example.com"],"subject":"Code: 1234","text":"Hello."}"#
        )
    }

    @Test
    func `an attachment is printed as its file name and its content as Base64 text`() throws {
        var message = Self.message
        message.attachments = [
            Lettermint.Message.Attachment(
                filename: try ISO.`9945`.Filename("note.txt"),
                content: IETF.RFC.`4648`.Base64.Bytes(bytes: "fo".utf8.map(Byte.init(bitPattern:)))
            )
        ]
        let request = try Lettermint.API.router.request(for: .send(message))

        #expect(try Lettermint.API.Laws.reads(.send(message)))
        #expect(
            Swift::String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"{"from":"sender@example.com","to":["person@example.com"],"reply_to":["help@example.com"],"subject":"Code: 1234","text":"Hello.","attachments":[{"filename":"note.txt","content":"Zm8="}]}"#
        )
    }

    @Test(.timeLimit(.minutes(1)))
    func `a refusal is the status Lettermint answered`() async {
        let lettermint = Lettermint.API(sending: { _ in HTTP.Router.Response(status: .unprocessableContent) })

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent, reason: nil)) { try await lettermint.send(Self.message) }
    }
}

extension Lettermint.API.Test.Integration {
    static let message = Lettermint.API.Test.Unit.message

    @Test(.timeLimit(.minutes(1)))
    func `the root built over the served fake keeps each message it was sent`() async throws {
        let sent = Interface::Interface.Recording<Lettermint.Message>()
        let lettermint = Lettermint.API(sending: Lettermint.API.served(.holding(sent)))

        try await lettermint.send(Self.message)

        #expect(sent.calls == [Self.message])
    }

    @Test(.timeLimit(.minutes(1)))
    func `the fake refuses a message without a recipient and keeps nothing`() async {
        let sent = Interface::Interface.Recording<Lettermint.Message>()
        let lettermint = Lettermint.API(sending: Lettermint.API.served(.holding(sent)))

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent, reason: nil)) {
            try await lettermint.send(Lettermint.Message(from: sender, to: [], subject: "Code: 1234", text: "Hello."))
        }
        #expect(sent.isEmpty)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a message sent through the answer ends as the implementation called directly`() async {
        let lettermint = Lettermint.API.holding(Interface::Interface.Recording())

        #expect(await Lettermint.API.Laws.answers(Self.message, as: lettermint))
        #expect(await Lettermint.API.Laws.answers(Lettermint.Message(from: sender, to: ["person@example.com"], subject: "Empty"), as: lettermint))
    }

    @Test(.timeLimit(.minutes(1)))
    func `the recording double of the root records each call as the root's call`() async throws {
        let recording = Interface::Interface.Recording<Lettermint.API.Call>()
        let lettermint = Lettermint.API(answering: Interface::Interface.Recorded(Lettermint.API.holding(Interface::Interface.Recording()), in: recording))

        try await lettermint.send(Self.message)

        #expect(recording.calls == [.send(Self.message)])
    }
}
