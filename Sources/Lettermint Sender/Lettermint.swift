#if Mail
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    import Lettermint
    import Lettermint_HTTP_Client
    import JSON
    import Mail

    extension Lettermint {
        static let limit = 500

        static func deliver(_ letters: [Email], over api: Lettermint.API) async -> [Result<Void, Mail.Undelivered>] {
            var results = [Result<Void, Mail.Undelivered>?](repeating: nil, count: letters.count)
            var batch: [(index: Int, message: Lettermint.SendBatchMailItem)] = []
            for (index, letter) in letters.enumerated() {
                do throws(Mail.Undelivered) {
                    batch.append((index, try Lettermint.SendBatchMailItem(letter)))
                } catch {
                    results[index] = .failure(error)
                }
            }
            var start = 0
            while start < batch.count {
                let chunk = Array(batch[start..<min(start + limit, batch.count)])
                start += limit
                do throws(Lettermint.Failure) {
                    let replies = try await api.send.batch.create(.init(), chunk.map(\.message))
                    for (offset, entry) in chunk.enumerated() {
                        guard offset < replies.count else {
                            results[entry.index] = .failure(.refused(reason: nil))
                            continue
                        }
                        results[entry.index] = Self.result(of: replies[offset])
                    }
                } catch {
                    for entry in chunk { results[entry.index] = .failure(Mail.Undelivered(error)) }
                }
            }
            return results.map { result in
                if let result { result } else { .failure(.unavailable) }
            }
        }

        private static func result(of reply: Lettermint.API.Send.Batch.Reply.Create) -> Result<Void, Mail.Undelivered> {
            guard case .other(let json) = reply, !json["error"].isNull else { return .success(()) }
            let explanation = Lettermint.Failure.Explanation(error: json["error"])
            return .failure(.refused(reason: Mail.Undelivered.reason(explanation.reason)))
        }
    }
#endif
