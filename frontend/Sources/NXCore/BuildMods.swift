import Foundation

/// The Build page's Mods picker: the DM_PORT_MODS choice made before building, because the patches are
/// baked into the game at build time. The build passes it as `--mods <choice>` to build_ipa_from_nsp.py
/// (dm/tools/port_mods.py), which wins over the per-game launch option for that build. Discovery here
/// mirrors port_mods.py so the picker can list mod names before the build starts.
package enum BuildMods {
    /// The choices that are always offered, in order. Their labels are launch.opt.DM_PORT_MODS.*.
    package static let baseChoices = ["all", "off", "exefs", "slot1", "slot2", "slot3"]

    private static let patchSuffixes: Set<String> = ["pchtxt", "ips", "ips32"]
    private static let reserved: Set<String> = ["all", "off", "none", "exefs", "romfs", "default", "0", "1"]

    /// The value a mod name is matched against, as port_mods.mod_key makes it.
    package static func modKey(_ name: String) -> String {
        var clean = name
        for ch in [",", "=", "\t", "\r", "\n"] { clean = clean.replacingOccurrences(of: ch, with: "_") }
        clean = clean.trimmingCharacters(in: .whitespaces)
        if reserved.contains(clean.lowercased()) || clean.lowercased().range(of: "^slot[0-9]+$", options: .regularExpression) != nil {
            clean += "_mod"
        }
        return clean
    }

    private static func patchFiles(in folder: String) -> [String] {
        let fm = FileManager.default
        guard let names = try? fm.contentsOfDirectory(atPath: folder) else { return [] }
        return names.sorted().filter { name in
            patchSuffixes.contains((name as NSString).pathExtension.lowercased())
                && fm.fileExists(atPath: (folder as NSString).appendingPathComponent(name))
        }
    }

    private static func isDirectory(_ path: String) -> Bool {
        var dir: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &dir) && dir.boolValue
    }

    /// Mod names under one mods root, in port_mods.discover_mod_files order: loose patch files first,
    /// then one folder per mod (its exefs/, exefs_patches/ or loose patch files), Atmosphere trees too.
    private static func names(inRoot root: String) -> [String] {
        let fm = FileManager.default
        var found: [String] = []
        func add(_ name: String) { if !found.contains(name) { found.append(name) } }
        let rootName = (root as NSString).lastPathComponent
        let own = patchFiles(in: (root as NSString).appendingPathComponent("exefs"))
            + patchFiles(in: (root as NSString).appendingPathComponent("ExeFS"))
        let loose = patchFiles(in: root)
        if !own.isEmpty || (!loose.isEmpty && !["mods", "exefs", "exefs_patches"].contains(rootName.lowercased())) {
            if !own.isEmpty || !loose.isEmpty { add(rootName) }
            return found
        }
        for file in loose { add((file as NSString).deletingPathExtension) }
        let subs = ((try? fm.contentsOfDirectory(atPath: root)) ?? []).sorted()
        for sub in subs {
            let path = (root as NSString).appendingPathComponent(sub)
            guard isDirectory(path), !sub.hasPrefix("."), !sub.hasPrefix("-"), !sub.hasPrefix("_") else { continue }
            if ["atmosphere", "contents"].contains(sub.lowercased()) {
                if let walk = fm.enumerator(atPath: path) {
                    for case let rel as String in walk where (rel as NSString).lastPathComponent == "exefs_patches" {
                        let tree = (path as NSString).appendingPathComponent(rel)
                        for mod in ((try? fm.contentsOfDirectory(atPath: tree)) ?? []).sorted()
                        where isDirectory((tree as NSString).appendingPathComponent(mod))
                            && !patchFiles(in: (tree as NSString).appendingPathComponent(mod)).isEmpty {
                            add(mod)
                        }
                    }
                }
                continue
            }
            let files = patchFiles(in: (path as NSString).appendingPathComponent("exefs"))
                + patchFiles(in: (path as NSString).appendingPathComponent("ExeFS"))
                + patchFiles(in: (path as NSString).appendingPathComponent("exefs_patches"))
                + patchFiles(in: path)
            if !files.isEmpty { add(sub) }
        }
        return found
    }

    /// The mods beside or inside the game's folder, as port_mods.auto_discover_mod_dirs looks:
    /// mods/, Mods/, <folder>_mods and <folder>-mods beside it, mods/ and Mods/ inside it.
    package static func discoveredNames(inputDir: String) -> [String] {
        guard !inputDir.isEmpty, isDirectory(inputDir) else { return [] }
        let parent = (inputDir as NSString).deletingLastPathComponent
        let name = (inputDir as NSString).lastPathComponent
        let roots = ["mods", "Mods", name + "_mods", name + "-mods"].map { (parent as NSString).appendingPathComponent($0) }
            + ["mods", "Mods"].map { (inputDir as NSString).appendingPathComponent($0) }
        var found: [String] = []
        var seenRoots: Set<String> = []
        for root in roots where isDirectory(root) {
            let resolved = (root as NSString).resolvingSymlinksInPath
            guard seenRoots.insert(resolved).inserted else { continue }
            for mod in names(inRoot: root) where !found.contains(mod) { found.append(mod) }
        }
        return found
    }

    /// Every picker choice: the base choices, then each discovered mod by name.
    package static func choices(discovered: [String]) -> [String] {
        baseChoices + discovered.map(modKey).filter { !baseChoices.contains($0) }
    }
}
