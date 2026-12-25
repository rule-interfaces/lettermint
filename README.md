# lettermint-api

Use this package when a program sends its mail through Lettermint.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/lettermint-api", branch: "main")`
- `.product(name: "Lettermint", package: "lettermint-api")`
- `.product(name: "Lettermint Types", package: "lettermint-api")`
- `.product(name: "Lettermint HTTP Client", package: "lettermint-api")`, which needs `traits: ["HTTPClient"]` on the `.package` line
- `.product(name: "Lettermint Sender", package: "lettermint-api")`
- `.product(name: "Lettermint Test Support", package: "lettermint-api")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Lettermint` (library)
- `Lettermint Types` (library)
- `Lettermint HTTP Client` (library)
- `Lettermint Sender` (library)
- `Lettermint Test Support` (library)

## Traits

- `HTTPClient`
- `Mail`
- `Generator`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Operations

### `LettermintContracts.API.Ping`

- `get()`: `GET /`

### `LettermintContracts.API.Send`

- `create(_:_:)`: `POST /`

### `LettermintContracts.API.Send.Batch`

- `create(_:_:)`: `POST /`

## Laws

- `Lettermint.API.Laws.answers(_:as:)`
- `Lettermint.API.Laws.reads(_:)`
