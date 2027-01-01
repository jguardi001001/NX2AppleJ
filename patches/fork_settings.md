## NX2Apple Fork Settings

The following settings and behaviours are added by the NX2Apple fork on top of upstream `docs/settings.md`.

### Mix with other audio

iPhone and iPad only (available on the start screen and in the in-game menu, not in the Mac settings window). Off by default: the game pauses audio from other apps such as music or podcasts. Turn it on to keep other apps playing alongside the game. Either way, game audio still plays when the silent switch is on.

### Touch controls size and left stick

**Size** (small, medium or large) sets the size of the on-screen controls, and **Left stick** (corner, higher or inward) sets where the left stick sits. They are the same two choices as in the shell's settings, for a game's own app. A size that does not fit the screen moves toward medium, and the player's arrangement of single controls in the shell (`DM_TOUCH_LAYOUT`) is not edited here. The controller layout (2D, 3D, Tap) stays in the in-game menu.

### In-game menu and TV play

On iPhone and iPad, with a TV connected and a physical controller paired, both the touch controls and the settings gear hide. Disconnect the controller to use touch again, or disconnect the TV to bring the picture and gear back to the device in its earlier mode. The in-game menu also includes **Mix with other audio** on iPhone and iPad.

### Picture

On iPhone and iPad, in landscape, **Picture** is Fit, Fill or Stretch. Fit shows the whole picture with bars. Fill crops the picture to cover the screen, so things near the edges can be cut off. Stretch scales the whole picture to the screen without cropping, so it looks wider than it should. It is in the game's settings before Play and in the in-game menu, and it turns Custom viewport off.

### Mods

ExeFS code-patch mods (.pchtxt, .ips and .ips32 files) go in a `mods` folder beside or inside the game folder, one folder per mod with its patch files in an `exefs` subfolder or directly in the mod folder. **Mods** in the game's settings chooses All mods, Off, ExeFS only, Mod slot 1 to 3, or a named mod once the names are listed. **Mods folder** chooses where the build looks. The patches are written into the game when it is built, so a change counts from the next build and the game must be rebuilt. The launcher's Build page has the same **Mods** picker under the Mac / iOS target choice, before building, with the discovered mod names listed. It passes `--mods` to the build and wins over the game's setting for that build. From a terminal, `python3 dm/tools/port_mods.py list-mods <game folder>` lists the mods and `python3 scripts/build_ipa_with_mods.py --mods slot1 <game folder> ...` builds with one slot.

### Older iPhones and iPads

An iPhone 13 or earlier (and an A16 iPhone) has no BC texture formats in its GPU, so BC textures are decoded on the CPU when they upload. The **Older hardware** setting in the game's settings controls this. **Automatic** (the default) turns CPU decoding on only when the GPU needs it, **On** forces it on any device, and **Off** turns it off, so such a device is refused at start. It costs CPU time while textures load and the decoded textures take more memory, so a heavy game can run slower or use more memory than on a newer phone. A change applies from the next launch. `DM_BC_CPU=auto`, `1` or `0` in env.txt sets the same thing. For a standalone IPA, the **Older hardware** switch on the launcher's Build page (under the Mac / iOS target choice, before building) bakes `DM_BC_CPU=1` into the IPA itself, so it wins over the game's setting. Off bakes nothing and the game's setting decides. **This does not make an older device run the games by itself**: the games also need Metal 4, which an iPhone 13 or earlier, an A16 iPhone and an A14 iPad do not have, so such a device is refused at start with that reason on screen, whatever Older hardware is set to. A supported device is an iPhone 15 Pro or newer (A17 Pro or later) or an iPad with an M1 chip or later.

### Fork settings in a file

| Setting | Variable | Values |
|---|---|---|
| Mix with other audio | `DM_AUDIO_MIX` | `1`, `0` |
| Touch controls size | `DM_TOUCH_SIZE` | `small`, `medium`, `large` |
| Left stick of the touch controls | `DM_TOUCH_STICK` | `corner`, `higher`, `inward` |
| Picture | `DM_PICTURE_FIT` | `fit`, `fill`, `stretch` |
| Mods | `DM_PORT_MODS` | `all`, `off`, `exefs`, `slot1`, `slot2`, `slot3`, or mod names |
| Mods folder | `DM_PORT_MODS_DIR` | `default`, `nsp_sibling`, `nsp_inner`, `documents`, `icloud`, `cheats` |
| Older hardware | `DM_BC_CPU` | `auto`, `1`, `0` |
