public import Coder
public import Form
public import JSON

extension Lettermint {
    public static func has(_ json: JSON, _ keys: [String]) -> Bool {
        let present = Set((json.object ?? []).map(\.key))
        return keys.allSatisfy(present.contains)
    }
    public static func read<C: Form.Coding>(_ coder: C, _ node: Form.Node) -> C.Output? {
        var node = node
        return try? coder.parse(&node)
    }
    public indirect enum Indirect<Value: Hashable & Sendable & JSON.Coded>: Hashable, Sendable, JSON.Coded {
        case value(Value)
        public static var coder: Lettermint.Alternatives<Self> {
            .init(
                read: { (json: JSON) throws(JSON.Error) in .value(try Value.coder.parse(json: json)) },
                write: { (value: Self) throws(JSON.Error) in
                    switch value {
                    case .value(let value): try Value.coder.json(value)
                    }
                }
            )
        }
    }
    public enum Expandable<Value: Hashable & Sendable & JSON.Coded>: Hashable, Sendable, JSON.Coded {
        case id(String)
        indirect case object(Value)
        public static var coder: Lettermint.Alternatives<Self> {
            .init(
                read: { (json: JSON) throws(JSON.Error) in json.isString ? .id(try String.coder.parse(json: json)) : .object(try Value.coder.parse(json: json)) },
                write: { (value: Self) throws(JSON.Error) in
                    switch value {
                    case .id(let id): .string(id)
                    case .object(let value): try Value.coder.json(value)
                    }
                }
            )
        }
    }
    public enum Change<Value: Hashable & Sendable>: Hashable, Sendable {
        case removed
        case set(Value)
    }
    public struct Alternatives<Output> {
        let read: @Sendable (JSON) throws(JSON.Error) -> Output
        let write: @Sendable (Output) throws(JSON.Error) -> JSON
        public init(read: @escaping @Sendable (JSON) throws(JSON.Error) -> Output, write: @escaping @Sendable (Output) throws(JSON.Error) -> JSON) {
            self.read = read
            self.write = write
        }
    }
}
extension Lettermint.Alternatives: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Output { try read(try JSON.coder.parse(&input)) }
    public func serialize(_ output: borrowing Output, into buffer: inout [UInt8]) throws(JSON.Error) { JSON.Encode.encode(try write(copy output).value, into: &buffer) }
}

extension Lettermint {
    public struct Choices<Output> {
        let read: @Sendable (Form.Node) throws(Form.Error) -> Output
        let write: @Sendable (Output, inout Form.Node) throws(Form.Error) -> Void
        public init(read: @escaping @Sendable (Form.Node) throws(Form.Error) -> Output, write: @escaping @Sendable (Output, inout Form.Node) throws(Form.Error) -> Void) {
            self.read = read
            self.write = write
        }
    }
}
extension Lettermint.Choices: Form.Coding {
    public typealias Input = Form.Node
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Output { try read(input) }
    public func serialize(_ output: borrowing Output, into buffer: inout Form.Node) throws(Form.Error) { try write(copy output, &buffer) }
}
extension Lettermint.Change: Form.Coded where Value: Form.Coded {
    public static var fields: Lettermint.Choices<Self> {
        .init(
            read: { (node: Form.Node) throws(Form.Error) in
                if node == .value("") { return .removed }
                var node = node
                return .set(try Value.fields.parse(&node))
            },
            write: { (value: Self, node: inout Form.Node) throws(Form.Error) in
                switch value {
                case .removed: node = .value("")
                case .set(let value): try Value.fields.serialize(value, into: &node)
                }
            }
        )
    }
}
