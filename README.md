# mumble-media

An unofficial patch for the **Mumble 1.5.939** desktop client that shows media inside the chat.
The server is not changed, and people on the normal client just see links.

## Features
- Players under direct video and audio links, with seek and volume.
- YouTube, Tenor, Giphy, Vimeo, Twitch, TikTok, Reddit, X (including fixupx, fxtwitter and vxtwitter) and Streamable links, fetched with `yt-dlp` (not every post works).
- X posts, and any link shaped like /user/status/number, show as cards with text and photos, using the FxTwitter service.
- Linked GIFs autoplay. Other media loads when you click.
- Oversized attached images shrink to fit the window.
- Black bars are trimmed from vertical YouTube videos where nothing is ever drawn in them.

## Packages
- **Ubuntu 24.04 (64-bit):** download the `.deb` from the Releases page, then `sudo apt install ./mumble-media_*.deb`.
- **Arch / CachyOS:** `git clone https://github.com/YOUR_USERNAME/mumble-media.git && cd mumble-media/arch && makepkg -si`

Start either one with `mumble-media` or the "Mumble Media" menu entry.

## Install (Linux)
For Arch-based (including CachyOS) and Debian/Ubuntu-based systems:

```bash
git clone https://github.com/YOUR_USERNAME/mumble-media.git && bash mumble-media/setup.sh
```

The script asks for your password to install packages, then builds into `~/mumble-media-build`.
Close any running Mumble, then start it with:

```bash
~/mumble-media-build/build/mumble
```

Your normal Mumble install is left in place. The two likely share settings, so back up your certificate first
(Configure > Certificate Wizard).

## Update
```bash
git -C mumble-media pull && bash mumble-media/setup.sh
```

## Uninstall
Delete `~/mumble-media-build` and the `mumble-media` folder. Installed packages stay.

## Privacy
Loading media contacts the site hosting it, which can see your IP address.
**Linked GIFs and X post cards load without a click.** Cards contact api.fxtwitter.com and X image servers.


## Troubleshooting
| Problem | Try |
|---|---|
| Package signature errors on CachyOS | Fix your mirrors and run `sudo pacman -Syy` before the script |
| YouTube fails | Update `yt-dlp` (needs Deno). Debian/Ubuntu packages may be too old |
| Black or misplaced video | `QT_QPA_PLATFORM=xcb ~/mumble-media-build/build/mumble` |
| No sound | Check Mumble's playback stream in your system volume mixer |

## License
Mumble is BSD-licensed; see `LICENSE`. This project is not affiliated with the Mumble developers.

## Windows (experimental)
Run the "Windows installer" workflow under the repository's Actions tab. YouTube and similar links also need:

```
winget install yt-dlp.yt-dlp DenoLand.Deno Gyan.FFmpeg
```
