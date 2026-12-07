// Copyright (c) 2021 Spotify AB.
//
// Licensed to the Apache Software Foundation (ASF) under one
// or more contributor license agreements.  See the NOTICE file
// distributed with this work for additional information
// regarding copyright ownership.  The ASF licenses this file
// to you under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance
// with the License.  You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.

import XCTest
@testable import XCRemoteCache

final class ConfigurationMismatchErrorTests: XCTestCase {
    func testConfigurationNotAvailableDescription() {
        let error = ConfigurationMismatchError.configurationNotAvailable(
            requested: "EnterpriseDev-iphoneos",
            available: ["marker/Debug-iphonesimulator", "marker/Debug-iphoneos"]
        )

        let description = error.description
        XCTAssertTrue(description.contains("EnterpriseDev-iphoneos"), "Should mention requested configuration")
        XCTAssertTrue(description.contains("Available configurations"), "Should list available configurations")
        XCTAssertTrue(description.contains("marker/Debug-iphonesimulator"), "Should list specific available configuration")
        XCTAssertTrue(
            description.contains("marker/Debug-iphoneos"),
            "Should list all available configurations"
        )
    }

    func testConfigurationNotAvailableWithEmptyList() {
        let error = ConfigurationMismatchError.configurationNotAvailable(
            requested: "Debug",
            available: []
        )

        let description = error.description
        XCTAssertTrue(description.contains("none found"), "Should indicate no configurations found")
    }

    func testPlatformNotAvailableDescription() {
        let error = ConfigurationMismatchError.platformNotAvailable(
            requested: "watchsimulator",
            available: ["iphonesimulator", "macosx"]
        )

        let description = error.description
        XCTAssertTrue(description.contains("watchsimulator"), "Should mention requested platform")
        XCTAssertTrue(description.contains("Available platforms"), "Should list available platforms")
        XCTAssertTrue(description.contains("iphonesimulator"), "Should list specific available platform")
    }

    func testPlatformNotAvailableWithEmptyList() {
        let error = ConfigurationMismatchError.platformNotAvailable(
            requested: "watchsimulator",
            available: []
        )

        let description = error.description
        XCTAssertTrue(description.contains("none found"), "Should indicate no platforms found")
    }
}