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

final class SPMProjectDetectorTests: XCTestCase {
    var tempDir: URL!

    override func setUp() {
        super.setUp()
        tempDir = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("SPMTests-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDir)
        super.tearDown()
    }

    func testSPMProjectDetection() {
        let projectURL = tempDir.appendingPathComponent("TestProject")
        try? FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)
        try? "{}".write(to: projectURL.appendingPathComponent("Package.swift"), atomically: true, encoding: .utf8)

        let detector = DefaultSPMProjectDetector()
        let isSPM = detector.detectSPMProject(at: projectURL)
        XCTAssertTrue(isSPM, "Should detect SPM project with Package.swift")
    }

    func testNonSPMProjectDetection() {
        let projectURL = tempDir.appendingPathComponent("NonSPMProject")
        try? FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)

        let detector = DefaultSPMProjectDetector()
        let isSPM = detector.detectSPMProject(at: projectURL)
        XCTAssertFalse(isSPM, "Should not detect SPM without Package.swift")
    }

    func testCreateSPMConfiguration() {
        let projectURL = tempDir.appendingPathComponent("TestSPMProject")
        try? FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)
        try? "{}".write(to: projectURL.appendingPathComponent("Package.swift"), atomically: true, encoding: .utf8)

        let detector = DefaultSPMProjectDetector()
        do {
            let config = try detector.createSPMConfiguration(at: projectURL)
            XCTAssertFalse(config.enableSwiftDriverIntegration, "SPM should have Swift driver disabled")
            XCTAssertEqual(config.artifactMaximumAge, 30, "SPM should use default artifact age")
        } catch {
            XCTFail("Should not throw for valid SPM project: \(error)")
        }
    }

    func testCreateSPMConfigurationFailsForNonSPMProject() {
        let projectURL = tempDir.appendingPathComponent("NonSPMProject")
        try? FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)

        let detector = DefaultSPMProjectDetector()
        XCTAssertThrowsError(try detector.createSPMConfiguration(at: projectURL)) { error in
            guard case DefaultSPMProjectDetector.SPMError.notAnSPMProject = error else {
                XCTFail("Should throw notAnSPMProject error, got: \(error)")
                return
            }
        }
    }
}