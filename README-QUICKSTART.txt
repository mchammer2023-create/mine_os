MineOS — Quickstart Launcher Package
====================================

1. Extract all files from this ZIP into your local project folder right next to your 'credetials' (or 'credentials') folder:
   - CLAUDE.md
   - PLAN.md
   - run-mineos-build.ps1
   - run-mineos-build.bat

2. Double-click 'run-mineos-build.bat' (or run '.\run-mineos-build.ps1' in PowerShell).
   Claude Code will automatically execute Phase 0 through Phase 7, validate all scripts, and push every phase to:
   https://github.com/mchammer2023-create/mine-os

3. Once Phase 7 pushes, GitHub Actions builds the full Ubuntu 24.04 MineOS ISO in the cloud.
   Download your finished 'mineos-24.04-amd64.iso' from:
   https://github.com/mchammer2023-create/mine-os/releases
