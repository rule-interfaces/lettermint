#if Mail
    public import HTTP
    public import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    public import Lettermint
    import Lettermint_HTTP_Client
    public import Mail

    extension Mail.Sender {
        public static func lettermint(_ api: Lettermint.API) -> Mail.Sender {
            Mail.Sender(
                sendLetter: { input throws(Mail.Undelivered) in
                    let message = try Lettermint.Message(input.letter)
                    do throws(Lettermint.Failure) {
                        try await api.send(message)
                    } catch {
                        throw Mail.Undelivered(error)
                    }
                },
                sendLetters: { input in
                    await Lettermint.deliver(input.letters, over: api)
                }
            )
        }

        public static func lettermint(token: String, client: HTTP.Client) -> Mail.Sender {
            do throws(IETF.RFC.`9110`.Field.Error) {
                return lettermint(Lettermint.API(over: try Lettermint.client(token: Lettermint.Token(token), over: client)))
            } catch {
                return lettermint(Lettermint.API(send: { _ throws(Lettermint.Failure) in throw .unreachable }, batch: { _ throws(Lettermint.Failure) in throw .unreachable }))
            }
        }
    }
#endif
