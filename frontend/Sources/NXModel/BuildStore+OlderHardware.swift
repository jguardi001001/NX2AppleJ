import Foundation
import NXCore

extension BuildStore {
    nonisolated package static let olderHardwareBuildKey = "olderHardwareBuild"

    /// A queued entry's snapshotted Older hardware switch, nil to follow the Build page switch.
    package var queuedOlderHardware: Bool? {
        get { seenShadersProbe.queuedOlderHardware }
        set { seenShadersProbe.queuedOlderHardware = newValue }
    }

    /// Whether this build bakes `DM_BC_CPU=1` into the iPhone app's env file (GameMenuText.envFile).
    /// The Build page switch is the build-time choice for a standalone IPA. On wins over the per-game
    /// Older hardware launch option for that IPA, because the baked env.txt is read at every launch.
    /// Off bakes nothing, so the launch option (Automatic by default) decides, and a newer iPhone
    /// keeps the native BC path. This row is the launcher's own, so it shows before any engine sync.
    package var olderHardwareForBuild: Bool { queuedOlderHardware ?? olderHardwareBuild }
}
