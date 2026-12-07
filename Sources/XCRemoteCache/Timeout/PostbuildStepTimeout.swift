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

import Foundation

/// Error thrown when a postbuild step exceeds the configured timeout
public enum PostbuildStepTimeoutError: Error, CustomStringConvertible {
    case exceeded(timeout: TimeInterval, targetName: String)

    public var description: String {
        switch self {
        case .exceeded(let timeout, let targetName):
            return """
            Postbuild step for target '\(targetName)' exceeded timeout of \(timeout) seconds.
            This may indicate:
            1. Slow network connection during artifact upload
            2. Large artifact size causing prolonged upload time
            3. Network connectivity issues
            Suggested actions:
            - Increase 'postbuild_step_timeout' in .rcinfo if uploads are legitimately slow
            - Check network connectivity and cache server performance
            - Consider reducing artifact size (e.g., exclude unnecessary files)
            """
        }
    }
}

/// Monitors postbuild step duration and throws an error if it exceeds the timeout
public struct PostbuildStepTimeoutMonitor {
    private let timeout: TimeInterval
    private let targetName: String
    private let startDate = Date()

    public init(timeout: TimeInterval, targetName: String) {
        self.timeout = timeout
        self.targetName = targetName
    }

    /// Checks if the postbuild step has exceeded the timeout
    /// - Throws: PostbuildStepTimeoutError if timeout is exceeded
    public func check() throws {
        let elapsed = Date().timeIntervalSince(startDate)
        if elapsed > timeout {
            throw PostbuildStepTimeoutError.exceeded(timeout: timeout, targetName: targetName)
        }
    }
}