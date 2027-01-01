import Foundation
import NXCore

extension BuildStore {
    nonisolated package static let modsChoiceKey = "buildModsChoice"

    /// A queued entry's snapshotted Mods choice, nil to follow the Build page picker.
    package var queuedModsChoice: String? {
        get { seenShadersProbe.queuedModsChoice }
        set { seenShadersProbe.queuedModsChoice = newValue }
    }

    /// The choice this build passes as `--mods`: the queued snapshot, else the Build page picker.
    /// It wins over the per-game Mods launch option for this build, because the patches bake in now.
    package var modsChoiceForBuild: String { queuedModsChoice ?? modsChoice }

    /// Where the picker looks for mod names: beside or inside the game's folder (BuildMods).
    package var modsInputDir: String {
        if let folder = gameFolder { return folder.folder }
        return basePath.isEmpty ? gameDir : (basePath as NSString).deletingLastPathComponent
    }

    /// Mod names discovered beside or inside the game's folder, for the picker. Empty until a game is chosen.
    package var discoveredModNames: [String] { BuildMods.discoveredNames(inputDir: modsInputDir) }

    /// The per-game saved choice wins when a game is chosen, else the last choice made on the Build page.
    package func loadModsChoiceForCurrentGame() {
        guard let tid = detectedGameTitleID16 ?? gameTitleID, !tid.isEmpty,
              let saved = defaults.string(forKey: Self.modsChoiceKey + "." + tid.uppercased()) else { return }
        if saved != modsChoice { modsChoice = saved }
    }

    /// `--mods <choice>` for the build script, when the engine takes it. An older engine without the
    /// option would stop on unrecognized arguments, so it is asked first, like --fetch-cheats.
    package func modsArguments(capabilityDir: String) -> [String] {
        guard RepoLayout.supportsMods(capabilityDir) else { return [] }
        return ["--mods", modsChoiceForBuild]
    }
}
