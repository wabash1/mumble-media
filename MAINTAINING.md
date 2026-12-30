# Maintainer notes

## Publish
1. On GitHub, create an empty repository named `mumble-media` (no README or license).
2. Replace `YOUR_USERNAME` in `README.md`.
3. From this folder:

```bash
git init -b main
git add .
git commit -m "Inline media for Mumble 1.5.939"
git remote add origin https://github.com/YOUR_USERNAME/mumble-media.git
git push -u origin main
```

GitHub doesn't accept your account password for pushes. Use an SSH key or a personal access token.

## Release a change
Edit and test in your own source copy (`~/mumble`), not in `~/mumble-media-build`, which the script resets.

```bash
cd ~/mumble
git add -N src/mumble/VideoPlayer.h
git diff v1.5.939 > /path/to/this/repo/mumble-media.patch
```

Read the diff before committing, so unrelated local changes don't get shipped. Then commit and push.

## Before announcing
Run the README install command on a clean machine or new user account, then try an MP4, an HEVC file,
a GIF, a YouTube Short and a Discord link.

The Arch recipe keeps its own copy of the patch: after changing it, run `cp mumble-media.patch arch/` and raise `pkgrel` in `arch/PKGBUILD`.
