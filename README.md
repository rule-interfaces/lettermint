# lettermint

Use this package when a program sends its mail through Lettermint.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/lettermint", branch: "main")`
- `.product(name: "Lettermint", package: "lettermint")`
- `.product(name: "Lettermint HTTP Client", package: "lettermint")`
- `.product(name: "Lettermint Sender", package: "lettermint")`
- `.product(name: "Lettermint Test Support", package: "lettermint")`

## Products

- `Lettermint` (library)
- `Lettermint HTTP Client` (library)
- `Lettermint Sender` (library)
- `Lettermint Test Support` (library)

## Traits

- `HTTPClient`
- `Mail`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Lettermint

- `Lettermint` (enum)
- `Lettermint.API` (struct)
- `Lettermint.API.Interface` (protocol)
- `Lettermint.Delivery` (struct)
- `Lettermint.Failure` (enum)
- `Lettermint.Failure.Explanation` (struct)
- `Lettermint.Failure.Refusal` (struct)
- `Lettermint.Failure.Refusal.Body` (typealias)
- `Lettermint.Failure.Refusal.Buffer` (typealias)
- `Lettermint.Failure.Refusal.Failure` (typealias)
- `Lettermint.Failure.Refusal.Input` (typealias)
- `Lettermint.Failure.Refusal.Output` (typealias)
- `Lettermint.Message` (struct)
- `Lettermint.Message.Attachment` (struct)
- `Lettermint.Token` (struct)

### Lettermint_Test_Support

- `Lettermint.API.Laws` (enum)

## Operations

### `Lettermint.API`

- `send(_:)`: `POST /`
- `batch(_:)`: `POST /`

## Laws

- `Lettermint.API.Laws.answers(_:as:)`
- `Lettermint.API.Laws.reads(_:)`
