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

ExeFS code-patch mods (.pchtxt, .ips and .ips32 files) go in a `mods` folder beside or inside the game folder, one folder per mod with its patch files in an `exefs` subfolder or directly in the mod folder. **Mods** in the game's settings chooses All mods, Off, ExeFS only, Mod slot 1 to 3, or a named mod once the names are listed. **Mods folder** chooses where the build looks. The patches are written into the game when it is built, so a change counts from the next build and the game must be rebuilt. From a terminal, `python3 dm/tools/port_mods.py list-mods <game folder>` lists the mods and `python3 scripts/build_ipa_with_mods.py --mods slot1 <game folder> ...` builds with one slot.

### Older iPhones and iPads

An iPhone 13 or earlier (and an A16 iPhone) has no BC texture formats in its GPU, so BC textures are decoded on the CPU when they upload. This is automatic and needs no setting. It costs CPU time while textures load and the decoded textures take more memory, so a heavy game can run slower or use more memory than on a newer phone. `DM_BC_CPU=1` in env.txt forces CPU decoding on any device, and `DM_BC_CPU=0` turns it off.

### Fork settings in a file

| Setting | Variable | Values |
|---|---|---|
| Mix with other audio | `DM_AUDIO_MIX` | `1`, `0` |
| Touch controls size | `DM_TOUCH_SIZE` | `small`, `medium`, `large` |
| Left stick of the touch controls | `DM_TOUCH_STICK` | `corner`, `higher`, `inward` |
| Picture | `DM_PICTURE_FIT` | `fit`, `fill`, `stretch` |
| Mods | `DM_PORT_MODS` | `all`, `off`, `exefs`, `slot1`, `slot2`, `slot3`, or mod names |
| Mods folder | `DM_PORT_MODS_DIR` | `default`, `nsp_sibling`, `nsp_inner`, `documents`, `icloud`, `cheats` |
| CPU BC decoding | `DM_BC_CPU` | automatic, `1`, `0` |
