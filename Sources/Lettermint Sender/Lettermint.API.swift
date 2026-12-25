#if Mail
    import Lettermint

    extension Lettermint.API {
        static var unreachable: Self {
            Self(
                send: Lettermint.API.Send(
                    create: { _ throws(Lettermint.Failure) in throw .unreachable },
                    batch: Lettermint.API.Send.Batch(create: { _ throws(Lettermint.Failure) in throw .unreachable })
                ),
                ping: Lettermint.API.Ping(get: { _ throws(Lettermint.Failure) in throw .unreachable })
            )
        }
    }
#endif
