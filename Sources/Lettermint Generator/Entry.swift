#if Generator
    import OpenAPI_Interface_Command
#endif

@main enum Entry {
}

extension Entry {
    static func main() async {
        #if Generator
            await OpenAPI.Generator.Command.main()
        #else
            print("Run with --traits Generator.")
        #endif
    }
}
