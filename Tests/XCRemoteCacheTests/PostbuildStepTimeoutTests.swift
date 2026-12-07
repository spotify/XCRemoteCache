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

final class PostbuildStepTimeoutTests: XCTestCase {
    func testTimeoutNotExceeded() {
        let monitor = PostbuildStepTimeoutMonitor(timeout: 10, targetName: "TestTarget")
        // Should not throw if within timeout
        XCTAssertNoThrow(try monitor.check())
    }

    func testTimeoutExceeded() {
        // Create a monitor with very short timeout
        let monitor = PostbuildStepTimeoutMonitor(timeout: 0.001, targetName: "TestTarget")
        // Wait longer than the timeout
        Thread.sleep(forTimeInterval: 0.01)
        XCTAssertThrowsError(try monitor.check()) { error in
            guard case PostbuildStepTimeoutError.exceeded(let timeout, let targetName) = error else {
                XCTFail("Should throw PostbuildStepTimeoutError, got: \(error)")
                return
            }
            XCTAssertEqual(timeout, 0.001)
            XCTAssertEqual(targetName, "TestTarget")
        }
    }

    func testTimeoutErrorDescription() {
        let error = PostbuildStepTimeoutError.exceeded(timeout: 300, targetName: "MyTarget")
        let description = error.description
        XCTAssertTrue(description.contains("MyTarget"), "Should mention target name")
        XCTAssertTrue(description.contains("300"), "Should mention timeout value")
        XCTAssertTrue(description.contains("exceeded"), "Should indicate timeout was exceeded")
    }
}