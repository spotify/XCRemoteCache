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

/// Detects Swift Package Manager projects and creates appropriate XCRemoteCache configuration
public protocol SPMProjectDetector {
    /// Checks if a directory contains an SPM project
    func detectSPMProject(at url: URL) -> Bool
    /// Creates a minimal XCRemoteCache configuration for an SPM project
    func createSPMConfiguration(at url: URL) throws -> XCRemoteCacheConfig
}

public struct DefaultSPMProjectDetector: SPMProjectDetector {
    private let fileManager: FileManager

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    public func detectSPMProject(at url: URL) -> Bool {
        let packageFile = url.appendingPathComponent("Package.swift")
        return fileManager.fileExists(atPath: packageFile.path)
    }

    public func createSPMConfiguration(at url: URL) throws -> XCRemoteCacheConfig {
        guard detectSPMProject(at: url) else {
            throw SPMError.notAnSPMProject
        }

        // SPM doesn't allow customizing Build Settings, so we create a minimal config
        var config = XCRemoteCacheConfig(sourceRoot: url.path)
        // SPM mode: disable Swift driver integration (not supported in SPM)
        config.enableSwiftDriverIntegration = false
        // SPM mode: use default artifact maximum age
        config.artifactMaximumAge = 30
        return config
    }

    public enum SPMError: Swift.Error, CustomStringConvertible {
        case notAnSPMProject

        public var description: String {
            switch self {
            case .notAnSPMProject:
                return "The specified path does not contain a Swift Package Manager project (missing Package.swift)"
            }
        }
    }
}