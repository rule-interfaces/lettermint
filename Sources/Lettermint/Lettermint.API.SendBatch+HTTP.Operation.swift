public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110
public import JSON

extension Lettermint.API.SendBatch: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "v1/send/batch"
        HTTP.Body.json([Lettermint.Message].self)
    }
}
