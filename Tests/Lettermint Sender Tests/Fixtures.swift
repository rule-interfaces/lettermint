#if Mail
    import Email
    import IETF_RFC_5322

    func letter() throws -> Email {
        try Email(
            to: [Email.Address("person@example.com")],
            from: Email.Address("sender@example.com"),
            subject: "Code: 1234",
            text: "Hello.",
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
        )
    }
#endif
