"""The Build page's Mods picker: the DM_PORT_MODS choice made before building.

The patches bake into the game at build time, so the choice is passed as
``--mods <choice>`` to build_ipa_from_nsp.py (dm/tools/port_mods.py), winning
over the per-game launch option for that build. Discovery mirrors
port_mods.py so the picker can list mod names before the build starts.
"""
from __future__ import annotations

import re
from pathlib import Path

BASE_CHOICES = ['all', 'off', 'exefs', 'slot1', 'slot2', 'slot3']
PATCH_SUFFIXES = {'.pchtxt', '.ips', '.ips32'}
RESERVED = {'all', 'off', 'none', 'exefs', 'romfs', 'default', '0', '1'}


def mod_key(name: str) -> str:
    clean = re.sub(r'[,=\t\r\n]', '_', name).strip()
    if clean.lower() in RESERVED or re.fullmatch(r'slot\d+', clean.lower()):
        clean += '_mod'
    return clean


def _patch_files(folder: Path) -> list[Path]:
    if not folder.is_dir():
        return []
    return [c for c in sorted(folder.iterdir())
            if c.is_file() and c.suffix.lower() in PATCH_SUFFIXES]


def _names_in_root(root: Path) -> list[str]:
    found: list[str] = []

    def add(name: str) -> None:
        if name not in found:
            found.append(name)

    own = _patch_files(root / 'exefs') + _patch_files(root / 'ExeFS')
    loose = _patch_files(root)
    if own or (loose and root.name.lower() not in ('mods', 'exefs', 'exefs_patches')):
        if own or loose:
            add(root.name)
        return found
    for f in loose:
        add(f.stem)
    for sub in sorted(root.iterdir()):
        if not sub.is_dir() or sub.name.startswith(('.', '-', '_')):
            continue
        if sub.name.lower() in ('atmosphere', 'contents'):
            for tree in sorted(sub.rglob('exefs_patches')):
                for mod_dir in sorted(tree.iterdir()):
                    if mod_dir.is_dir() and _patch_files(mod_dir):
                        add(mod_dir.name)
            continue
        files = (_patch_files(sub / 'exefs') + _patch_files(sub / 'ExeFS')
                 + _patch_files(sub / 'exefs_patches') + _patch_files(sub))
        if files:
            add(sub.name)
    return found


def discovered_names(input_dir: str | Path | None) -> list[str]:
    """Mods beside or inside the game's folder, as port_mods.auto_discover_mod_dirs looks."""
    if not input_dir:
        return []
    folder = Path(input_dir)
    if not folder.is_dir():
        return []
    roots = [folder.parent / n for n in ('mods', 'Mods', f'{folder.name}_mods', f'{folder.name}-mods')]
    roots += [folder / n for n in ('mods', 'Mods')]
    found: list[str] = []
    seen: set[Path] = set()
    for root in roots:
        if not root.is_dir():
            continue
        resolved = root.resolve()
        if resolved in seen:
            continue
        seen.add(resolved)
        for name in _names_in_root(root):
            if name not in found:
                found.append(name)
    return found


def choices(discovered: list[str]) -> list[str]:
    return BASE_CHOICES + [k for k in (mod_key(n) for n in discovered) if k not in BASE_CHOICES]
