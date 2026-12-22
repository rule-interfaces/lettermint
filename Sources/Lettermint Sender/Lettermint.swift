#if Mail
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    import Lettermint
    import Lettermint_HTTP_Client
    import Mail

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
                    let deliveries = try await api.batch(chunk.map(\.message))
                    for (offset, entry) in chunk.enumerated() {
                        guard offset < deliveries.count else {
                            results[entry.index] = .failure(.refused(reason: nil))
                            continue
                        }
                        let error = deliveries[offset].error
                        results[entry.index] = error == nil ? .success(()) : .failure(.refused(reason: Mail.Undelivered.reason(error)))
                    }
                } catch {
                    for entry in chunk { results[entry.index] = .failure(Mail.Undelivered(error)) }
                }
            }
            return results.map { result in
                if let result { result } else { .failure(.unavailable) }
            }
        }
    }
#endif
