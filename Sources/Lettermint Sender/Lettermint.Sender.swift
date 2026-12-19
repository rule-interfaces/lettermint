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
                return lettermint(Lettermint.API(send: { _ throws(Lettermint.Failure) in throw .unreachable }, sendBatch: { _ throws(Lettermint.Failure) in throw .unreachable }))
            }
        }
    }

    extension Mail.Undelivered {
        init(_ failure: Lettermint.Failure) {
            switch failure {
            case .refused(let status): self = status.isClientError && status.code != 429 ? .refused : .unavailable
            case .unreachable, .unreadable: self = .unavailable
            }
        }
    }

    extension Lettermint {
        static let limit = 500

        static func deliver(_ letters: [Email], over api: Lettermint.API) async -> [Result<Void, Mail.Undelivered>] {
            var results = [Result<Void, Mail.Undelivered>?](repeating: nil, count: letters.count)
            var batch: [(index: Int, message: Lettermint.Message)] = []
            for (index, letter) in letters.enumerated() {
                do throws(Mail.Undelivered) {
                    batch.append((index, try Lettermint.Message(letter)))
                } catch {
                    results[index] = .failure(error)
                }
            }
            var start = 0
            while start < batch.count {
                let chunk = Array(batch[start..<min(start + limit, batch.count)])
                start += limit
                do throws(Lettermint.Failure) {
                    let deliveries = try await api.sendBatch(chunk.map(\.message))
                    for (offset, entry) in chunk.enumerated() {
                        results[entry.index] =
                            offset < deliveries.count && deliveries[offset].error == nil ? .success(()) : .failure(.refused)
                    }
                } catch {
                    for entry in chunk { results[entry.index] = .failure(Mail.Undelivered(error)) }
                }
            }
            return results.map { $0 ?? .failure(.unavailable) }
        }
    }
#endif
