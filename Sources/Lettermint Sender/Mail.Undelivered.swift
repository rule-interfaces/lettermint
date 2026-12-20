#if Mail
    public import HTTP
    public import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    public import Lettermint
    import Lettermint_HTTP_Client
    public import Mail

    extension Mail.Undelivered {
        init(_ failure: Lettermint.Failure) {
            switch failure {
            case .refused(let status): self = status.isClientError && status.code != 429 ? .refused : .unavailable
            case .unreachable, .unreadable: self = .unavailable
            }
        }
    }
#endif
