import Byte
public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension Lettermint.Failure {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension Lettermint.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response
    public typealias Output = Lettermint.Failure
    public typealias Buffer = HTTP.Router.Response
    public typealias Failure = HTTP.Router.Error
    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Lettermint.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        var reason: String?
        if let content = input.content, !content.isEmpty {
            do throws(JSON.Error) {
                let explanation = try Lettermint.Failure.Explanation.coder.parse(content.span)
                reason = explanation.message ?? explanation.error
            } catch {
                reason = nil
            }
        }
        input.content = nil
        return .refused(input.status, reason: reason)
    }

    public func serialize(_ output: Lettermint.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .refused(let status, let reason) = output else { throw .unprintable }
        buffer.status = status
        guard let reason else {
            buffer.content = nil
            return
        }
        var text: [UInt8] = []
        do throws(JSON.Error) {
            try Lettermint.Failure.Explanation.coder.serialize(Lettermint.Failure.Explanation(message: reason), into: &text)
        } catch {
            throw .unprintable
        }
        buffer.content = text.map(Byte.init(bitPattern:))
    }
}

extension Lettermint.Failure.Refusal: Swift.Equatable {}
extension Lettermint.Failure.Refusal: Swift.Hashable {}
