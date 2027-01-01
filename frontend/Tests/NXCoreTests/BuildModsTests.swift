import Foundation
import XCTest
@testable import NXCore

/// The Build page Mods picker discovery, mirroring dm/tools/port_mods.py.
final class BuildModsTests: XCTestCase {
    func testDiscoversModsBesideAndInsideTheGameFolder() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("nx-build-mods-\(UUID().uuidString)")
        let game = root.appendingPathComponent("Game")
        defer { try? fm.removeItem(at: root) }
        for path in ["mods/Alpha/exefs/a.pchtxt", "mods/Beta/b.ips", "mods/loose.ips32"] {
            let file = root.appendingPathComponent(path)
            try fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("x".utf8).write(to: file)
        }
        for path in ["mods/Gamma/exefs_patches/g.ips", "mods/Empty/readme.txt"] {
            let file = game.appendingPathComponent(path)
            try fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("x".utf8).write(to: file)
        }
        try fm.createDirectory(at: game, withIntermediateDirectories: true)

        XCTAssertEqual(BuildMods.discoveredNames(inputDir: game.path), ["loose", "Alpha", "Beta", "Gamma"])
        XCTAssertEqual(BuildMods.choices(discovered: ["Alpha", "all"]),
                       ["all", "off", "exefs", "slot1", "slot2", "slot3", "Alpha", "all_mod"])
        XCTAssertEqual(BuildMods.discoveredNames(inputDir: ""), [])
    }
}
