//
//  HelperToolsTest.swift
//  MonalXMPPUnitTests
//
//  Created by Matthew Fennell on 09/08/2026.
//  Copyright © 2026 monal-im.org. All rights reserved.
//

import Testing
import monalxmpp

struct HelperToolsTest {

    @Test(arguments: ["2026-08-09T19:51:11Z", "2026-08-09T19:51:11+00:00", "2026-08-09T19:51:11.000-00:00", "2026-08-09T19:51:11.000Z"])
    func `parseDateTime treats UTC XEP-0082 DateTimes as UTC`(_ dateString: String) {
        let expected = try! Date.ISO8601FormatStyle.iso8601.parse("2026-08-09T19:51:11Z")
        #expect(HelperTools.parseDateTime(dateString) == expected)
    }

    @Test(arguments: ["2026-08-09T17:51:11-02:00", "2026-08-09T18:51:11.000-01:00", "2026-08-09T20:51:11+01:00", "2026-08-09T21:51:11.000+02:00"])
    func `parseDateTime takes timezone offset into account when parsing non-UTC XEP-0082 DateTimes`(_ dateString: String) {
        let expected = try! Date.ISO8601FormatStyle.iso8601.parse("2026-08-09T19:51:11Z")
        #expect(HelperTools.parseDateTime(dateString) == expected)
    }

    @Test
    func `encodeRandomResource includes app name and platform`() {
        let resource = HelperTools.encodeRandomResource()

        #if SNIKKET_MIGRATION
        #expect(resource.contains("Snikket"))
        #else
        #expect(resource.contains("Monal"))
        #endif

        #if targetEnvironment(macCatalyst)
        #expect(resource.contains("macOS"))
        #else
        #expect(resource.contains("iOS"))
        #endif
    }

}
