#if Mail
    import HTTP_Router_Interface
    import Lettermint

    extension Lettermint.API {
        static var unreachable: Self { Self(sending: { _ in throw Lettermint.Failure.unreachable }) }
    }
#endif
