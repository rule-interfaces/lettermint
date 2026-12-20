#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import HTTP
    import HTTP_Client
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Lettermint_Sender
    import Mail
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `Sender of a text letter`() async throws {
            let letter = try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                text: "Hello.",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .init(202), headers: [], content: [])
            }
            let api = Lettermint.API(send: { _ throws(Lettermint.Failure) in }, batch: { _ throws(Lettermint.Failure) in [] })
            let sender = Mail.Sender.lettermint(api)
            Self.record("Lettermint.Message.init(_:)", expected: 4) {
                do throws(Mail.Undelivered) {
                    Benchmark.consume(try Lettermint.Message(letter))
                } catch {}
            }
            Self.record("Mail.Sender.lettermint(_:)", expected: 0) { Benchmark.consume(Mail.Sender.lettermint(api)) }
            Self.record("Mail.Sender.lettermint(token:client:)", expected: 20) {
                Benchmark.consume(Mail.Sender.lettermint(token: "secret", client: network))
            }
            Self.record("Mail.Sender.send(_:)", expected: 5) {
                do throws(Mail.Undelivered) {
                    try await sender.send(letter)
                } catch {}
            }
        }
    }
#endif
