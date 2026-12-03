"""One-command standalone builder for Main Pack + Optional Popup Menu VPKs."""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent


def _run(script_rel: str) -> None:
    cmd = [sys.executable, "-W", "error", str(REPO_ROOT / script_rel)]
    print(f"\n>>> Running: {' '.join(cmd)}")
    subprocess.run(cmd, check=True, cwd=str(REPO_ROOT))


def main() -> int:
    _run("src/main_pack/build_release.py")
    _run("src/popup_menu/build_release.py")

    dist_dir = REPO_ROOT / "dist"
    print("\n=== Built VPK Artifacts ===")
    for vpk in sorted(dist_dir.glob("*.vpk")):
        sha = hashlib.sha256(vpk.read_bytes()).hexdigest()[:12].upper()
        print(f"  {sha} | {vpk.stat().st_size:>10,} B | {vpk.relative_to(REPO_ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
