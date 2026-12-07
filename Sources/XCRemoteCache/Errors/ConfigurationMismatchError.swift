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

/// Error thrown when a requested build configuration is not available in the remote cache.
/// Provides clear diagnostics listing available configurations to help the user resolve the mismatch.
public enum ConfigurationMismatchError: Error, CustomStringConvertible {
    /// The requested configuration is not available in the remote cache
    case configurationNotAvailable(requested: String, available: [String])

    /// The requested platform is not available in the remote cache
    case platformNotAvailable(requested: String, available: [String])

    public var description: String {
        switch self {
        case .configurationNotAvailable(let requested, let available):
            let availableList = available.isEmpty
                ? "none found"
                : available.joined(separator: ", ")
            return """
            Requested configuration '\(requested)' is not available in the remote cache.
            Available configurations: \(availableList)
            Please ensure the producer has uploaded artifacts for this configuration, \
            or switch to an available configuration.
            """
        case .platformNotAvailable(let requested, let available):
            let availableList = available.isEmpty
                ? "none found"
                : available.joined(separator: ", ")
            return """
            Requested platform '\(requested)' is not available in the remote cache.
            Available platforms: \(availableList)
            Please ensure the producer has uploaded artifacts for this platform, \
            or switch to an available platform.
            """
        }
    }
}