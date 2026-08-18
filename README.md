<div align="center">

![media-dl-toolkit banner](https://capsule-render.vercel.app/api?type=waving&color=0:111214,100:0F2238&height=210&section=header&text=media-dl-toolkit&fontSize=46&fontColor=EDEDEC&animation=fadeIn&fontAlignY=36&desc=Two%20battle-tested%20Bash%20CLIs%20for%20YouTube%20%2B%20SoundCloud&descAlignY=55&descSize=17&descColor=8B939B)

<img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&weight=600&size=20&duration=3000&pause=800&color=EDEDEC&background=00000000&center=true&vCenter=true&width=650&lines=yt-dlp+%2B+ffmpeg%2C+wrapped+in+clean+Bash;Interactive+quality+picker+%C2%B7+playlist+ranges;Batch+SoundCloud+downloads+from+a+links+file;Zero+Python+boilerplate.+Just+two+scripts." alt="Typing SVG" />

<br>

[![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![yt-dlp](https://img.shields.io/badge/yt--dlp-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://github.com/yt-dlp/yt-dlp)
[![ffmpeg](https://img.shields.io/badge/ffmpeg-007808?style=for-the-badge&logo=ffmpeg&logoColor=white)](https://ffmpeg.org/)
[![Linux](https://img.shields.io/badge/Linux-111214?style=for-the-badge&logo=linux&logoColor=white)](https://www.kernel.org/)
[![License](https://img.shields.io/badge/License-MIT-7A2E2E?style=for-the-badge)](LICENSE)

</div>

<div align="center">

---
</div>

## 📖 About

**media-dl-toolkit** is a pair of self-contained Bash CLIs built on top of [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) — no Python glue code, no config files, just two scripts you drop in your `PATH` and use.

| Tool | Purpose |
|---|---|
| [`youtube-dl`](bin/youtube-dl) | Interactive YouTube downloader — live progress bar, smart quality picker, playlist item ranges, audio-only mode |
| [`sc-dl`](bin/sc-dl) | Batch SoundCloud downloader — single track or a whole links file, with format/quality control |

Built for people who live in the terminal and want downloads that **just work**, with sane defaults and clear error messages instead of cryptic yt-dlp stack traces.

---

## 🖼️ Preview

**`youtube-dl`** — interactive quality picker + live progress bar

```text
$ youtube-dl "https://www.youtube.com/watch?v=vsmKEGbBugA"
[*] Analyzing URL...

Available qualities
  1) 🟡 FHD   1920x1080    │  ~24.3 MB   ← recommended
  2) 🟢 HD    1280x720     │  ~14.1 MB
  3) 🔵 SD    854x480      │  ~7.8 MB

Quality [1-3] (default 1): 1

youtube-dl
  URL     : https://www.youtube.com/watch?v=vsmKEGbBugA
  Quality : 🟡 FHD 1920x1080  +  bestaudio
  Format  : mp4
  Output  : /home/user/Downloads

  [██████████████████████░░░░░░]  78.4%  ⚡ 3.2MiB/s  ⏱  ETA 00:07

[+] Done! 📁 Saved in: /home/user/Downloads
```

**`sc-dl`** — batch download from a links file

```text
$ sc-dl -f soundcloud_links.txt -o ~/Music --format flac
sc-dl
  Tracks   : 3
  Format   : flac
  Quality  : 0
  Output   : /home/user/Music

[*] (1/3) https://soundcloud.com/artist/track-one
[+] Done
[*] (2/3) https://soundcloud.com/artist/track-two
[+] Done
[*] (3/3) https://soundcloud.com/artist/track-three
[+] Done

[+] 3 downloaded, 0 failed — saved to: /home/user/Music
```

---

## ✨ Features

**`youtube-dl`**
- 🎚️ Interactive quality picker (auto-deduped by resolution, badge-ranked 🔴4K → ⚪LOW) or `-q` to skip straight to a target height
- 📊 Live in-place progress bar parsed from yt-dlp's own output
- 📃 Playlist support with `--items 1,3-5,9` style selection
- 🎵 `--audio-only` mode (best available, `.m4a`)
- 🧵 Container choice: `mp4` / `mkv` / `webm`
- 🖼️ Thumbnail + metadata embedding (toggle with `--no-meta`)
- 🔁 Auto-retries with clear guidance when YouTube throttles or 403s

**`sc-dl`**
- 📄 Single URL or batch download from a `links.txt` file
- 🧹 Automatically filters out non-track SoundCloud URLs (profiles, feeds, checkout links, etc.)
- 🎧 Format control: `mp3` · `m4a` · `flac` · `wav` · `opus` · `vorbis` · `best`
- 👀 `--dry-run` to preview exactly what would download
- 🍪 Cookie file support for private/age-restricted tracks
- 🛠️ One-command install/update for `yt-dlp` (pacman → pipx → pip → binary fallback)

---

## 📦 Requirements

- Linux / Bash 4+ (tested on Arch / Omarchy)
- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) — installed automatically via `--install`
- [`ffmpeg`](https://ffmpeg.org/) — required for merging/audio extraction

```bash
# Arch / Omarchy
sudo pacman -S ffmpeg yt-dlp
```

---

## 🚀 Installation

```bash
# 1. Clone the repo
git clone https://github.com/diea-abdeltwab/media-dl-toolkit.git
cd media-dl-toolkit

# 2. Make the scripts executable
chmod +x bin/youtube-dl bin/sc-dl

# 3. Symlink into your PATH
ln -s "$(pwd)/bin/youtube-dl" ~/.local/bin/youtube-dl
ln -s "$(pwd)/bin/sc-dl"      ~/.local/bin/sc-dl

# 4. Make sure ~/.local/bin is on your PATH, then verify
youtube-dl --check
sc-dl --help
```

---

## 🎬 Usage

### `youtube-dl`

```bash
# Interactive — paste a URL, pick a quality from the list
youtube-dl

# Download with the quality picker
youtube-dl "https://www.youtube.com/watch?v=vsmKEGbBugA"

# Skip the picker — grab 1080p directly
youtube-dl "https://www.youtube.com/watch?v=vsmKEGbBugA" -q 1080

# Audio only
youtube-dl "https://www.youtube.com/watch?v=vsmKEGbBugA" --audio-only

# Playlist — items 2 through 7, at 1080p, saved to ~/Videos
youtube-dl "https://www.youtube.com/playlist?list=PL8pYI62gCNsW..." --items 2-7 -q 1080 -o ~/Videos

# Force MKV container, verbose output
youtube-dl "https://youtu.be/..." -f mkv -v
```

### `sc-dl`

```bash
# Single track
sc-dl "https://soundcloud.com/artist/track"

# Batch from a links file
sc-dl -f soundcloud_links.txt

# Custom output folder + FLAC
sc-dl -f soundcloud_links.txt -o ~/Music --format flac

# Preview before downloading anything
sc-dl -f soundcloud_links.txt --dry-run

# Install / update yt-dlp
sc-dl --install
```

Run either tool with `-h` / `--help` for the full option list.

---

## 🗂️ Project Structure

```text
media-dl-toolkit/
├── bin/
│   ├── youtube-dl      # YouTube downloader
│   └── sc-dl            # SoundCloud batch downloader
├── LICENSE
└── README.md
```

---

## 🧭 Roadmap

- [ ] Config file support (`~/.config/media-dl-toolkit/config`) for persistent defaults
- [ ] Spotify → YouTube fallback matching for `sc-dl`-style batch downloads
- [ ] Optional systemd-run background mode for large playlists

---

## 🤝 Contributing

Issues and PRs are welcome — if you hit a yt-dlp edge case these scripts don't handle gracefully, open an issue with the URL type (not the link itself if it's private) and the error output.

---

## 📜 License

Released under the [MIT License](LICENSE).

---

<div align="center">

### 👤 Author

**Diea Abdeltwab** — Data Engineer · Software Engineer

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/diea-abdeltwab/)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/diea-abdeltwab)
[![Email](https://img.shields.io/badge/Email-D14836?style=for-the-badge&logo=gmail&logoColor=white)](mailto:dieaabdeltwab2024@gmail.com)

![media-dl-toolkit footer](https://capsule-render.vercel.app/api?type=waving&color=0:0F2238,100:111214&height=100&section=footer)

</div>
