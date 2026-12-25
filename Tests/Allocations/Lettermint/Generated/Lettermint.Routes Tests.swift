#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Lettermint
    import Testing

    extension Allocations {
        @Test
        func `Routes 1`() {
            Self.record("LettermintContracts.API.Send.Batch.Create.route", expected: 2) { Benchmark.consume(LettermintContracts.API.Send.Batch.Create.route) }
            Self.record("LettermintContracts.API.Send.Create.route", expected: 2) { Benchmark.consume(LettermintContracts.API.Send.Create.route) }
            Self.record("LettermintContracts.API.Ping.Get.route", expected: 2) { Benchmark.consume(LettermintContracts.API.Ping.Get.route) }
        }
    }
#endif
