# Watameen for Omarchy

![Super+D explains bank beside a river, then in a loan. In a PDF about the Moon, a second check corrects a wrong first answer when Enter is pressed. A box drawn around a diagram gets an explanation, D adds detail, and Tab opens a follow-up question answered with a coin experiment.](preview.gif)

Ask “What does this mean?” anywhere with Super+D. Highlight a word or phrase on a website, in a PDF or in any app, then press the shortcut. Watameen explains it in context so you can quickly grasp difficult ideas without losing your place. For a screenshot, press Super+D with nothing selected and draw a box around the part you want explained.

## Install

Run this command in a terminal inside your Hyprland session on x86-64 Omarchy:

```bash
omarchy plugin add https://github.com/elemri/watameen-omarchy.git --enable
```

Then press **Set up Watameen** in the bar. Adding the plugin installs nothing and starts no daemon (it only checks
GitHub once a day for the new-version dot). Pressing the button opens Omarchy's terminal, downloads the pinned 0.1.2
release (3.7 MB), checks its SHA-256, checks for a local vision AI on your computer, shows the
[terms](https://github.com/elemri/watameen-omarchy/blob/main/review/v0.1.2/TERMS.txt), and asks before downloading a
model (about 4.3 GB) or installing Watameen. Once set up, the usual Watameen icon takes its place.

- **Computer:** x86-64 Omarchy in Hyprland, plus a GPU that runs CUDA 12.8 (NVIDIA) or Vulkan for Watameen's own
  downloaded models (a running local AI server handles its own hardware, and a selected local file on the light profile
  can also run on CPU). [Dependencies](#dependencies) lists the rest.
- **Screenshots** need a model that understands pictures.
- **Review first:** the [0.1.0 installer](https://github.com/elemri/watameen-omarchy/tree/main/review/v0.1.0), the
  [0.1.1 installer](https://github.com/elemri/watameen-omarchy/tree/main/review/v0.1.1), and the
  [0.1.2 installer with its download limits and terms](https://github.com/elemri/watameen-omarchy/tree/main/review/v0.1.2).

<details>
<summary>Manual install (five lines, without the bar button)</summary>

Run these lines in a terminal inside your Hyprland session on x86-64 Omarchy. The second line checks the download
against the SHA-256 printed here and stops everything after it if they differ:

```bash
curl -fLO https://github.com/elemri/watameen-omarchy/releases/download/v0.1.2/watameen-0.1.2-omarchy-x86_64.tar.gz &&
echo "bdd94f248400ad9e90571700d7999faad6cb3ae27eaea18bfc5a24db957641e3  watameen-0.1.2-omarchy-x86_64.tar.gz" | sha256sum -c - &&
tar -xzf watameen-0.1.2-omarchy-x86_64.tar.gz &&
cd watameen-0.1.2-omarchy-x86_64 &&
./install
```

`./install` needs no administrator privileges. It first looks for a model already on your computer; if it finds none, it
downloads one (about 4.2 to 4.4 GB) and checks it by SHA-256. It adds the Super+D binding (Super+Alt+D when Super+D is
taken) and starts Watameen. Keep the extracted folder: to remove a manual install later, run `./install --remove` inside
it.

</details>

## Remove

```bash
~/.config/omarchy/plugins/io.github.elemri.watameen/setup --remove && omarchy plugin remove io.github.elemri.watameen
```

This stops Watameen, restores the shortcuts it changed, and removes the bar item. Your backups, settings and downloaded
model stay; delete `~/.local/share/watameen/omarchy-model` to remove the model too.

## Privacy

- Highlights, screenshots and answers stay on your computer by default. There is no account, analytics or tracking.
- Checks and web lookups are off until you add your own key for the AI you choose (Claude, Codex or Gemini), or agree in `watameen setup` to its `claude` or `codex` sign-in (checks and questions; lookup only with Codex), and say yes. A key is billed by its provider's API; a sign-in uses your plan's allowance. They never send the screenshot, page, window title or history.
- Feedback with the F key is off until you turn it on, and sends only the comment you write, the highlight and the answer on the card.
- The only other requests are downloads (GitHub and Hugging Face) and, from the bar item, one GitHub request a day for the new-version dot.

The full list is section 5 of `TERMS.txt` in the archive, repeated under [Privacy in full](#privacy-in-full).

## For coding agents

Run these in a terminal inside the user's Hyprland session. No administrator privileges are needed; do not add them.

1. Before you start, ask the user one question that covers everything: may you add Watameen (which Omarchy runs without a sandbox), do they accept the [terms](https://github.com/elemri/watameen-omarchy/blob/main/review/v0.1.2/TERMS.txt), may you download Watameen's suggested local model (about 4.3 GB) if no vision-capable local AI is found, and if they already have one (Ollama or LM Studio), should Watameen use it or download Watameen's model instead? If they want to pick a specific model themselves, have them press **Set up Watameen** in the bar instead.
2. After a yes, add and enable the plugin:
   ```bash
   omarchy plugin add https://github.com/elemri/watameen-omarchy.git --enable --yes
   ```
3. Run setup without keyboard input, passing the user's choice (`--use-existing` to use their local vision AI, or `--download` to download Watameen's suggested model; omit both only when no vision-capable local AI is present). The download can take several minutes, so run it in the background and write its output to a file:
   ```bash
   ~/.config/omarchy/plugins/io.github.elemri.watameen/setup --yes --download
   ```
   Use `--yes --use-existing` instead if the user chose their existing local AI.
4. It worked when the output ends with `Ready. Highlight a word, leave the pointer on it and press Super+D.` (or `Super+Alt+D`) and the exit code is 0. If it says Super+D is already taken, have the user run `~/.config/omarchy/plugins/io.github.elemri.watameen/setup` (with `--download` or `--use-existing` if they already chose one, without `--yes`) in a terminal to confirm `Super+Alt+D`.
5. Ask the user to test it with the shortcut setup confirmed: highlight a word with the mouse, leave the pointer on it and press that shortcut.
6. Leave the menus to the user: `watameen settings`, `watameen models` and `watameen setup`. Never type or store a key for them.
7. To remove Watameen, run `~/.config/omarchy/plugins/io.github.elemri.watameen/setup --remove && omarchy plugin remove io.github.elemri.watameen`.

## Dependencies

- Bar item: Omarchy's shell (Quickshell), `pgrep` from procps-ng, Python 3, curl and git.
- Watameen: Python 3.12 or later, GTK 4.14 or later, gtk4-layer-shell, wl-clipboard, grim, slurp, curl, and a GPU
  that runs CUDA 12.8 (NVIDIA) or Vulkan for Watameen's own downloaded models (not required when connecting to a running
  local AI server or running a selected light-profile file on CPU). The model and its runtime are separate downloads
  under their publishers' licenses; `THIRD-PARTY.txt` in the archive lists the licenses of the components inside it.

## Privacy in full

- The bar item sends no reading, highlight or setting anywhere. Every 15 seconds it checks locally whether
  `~/.local/bin/watameen` is executable, whether `watameend` runs (`/usr/bin/pgrep`), and which app version is installed.
  Each local check has a two-second deadline. An isolated Python process accepts only regular files, not symbolic links.
  It reads at most 16 KiB of installed state or plugin manifest plus one byte to detect overflow, and sends nothing to
  the bar on overflow. It checks only metadata for the app command (up to 64 MiB).
  It opens Omarchy's terminal with `setup` only when you press **Set up Watameen** or press the bar icon while the
  new-version dot is showing (updating the plugin first through Omarchy when a newer release is out).
- Before `setup` runs, the running bar item checks it against the SHA-256 written in `Widget.qml`. After a plugin
  update it checks the new `setup` against the exact commit of the announced release instead. The check is part of the
  command the bar already holds, so an update cannot replace it. It accepts only an executable regular file of at most
  64 KiB, not a symbolic link, reads it once (up to one byte more, to detect overflow) and runs those same bytes. The
  check has a two-second deadline. Otherwise nothing from `setup` runs and the terminal says so. `setup` in turn runs
  Watameen's installer only from a private copy, unpacked from the archive bytes that matched its SHA-256.
- Once a day (and once when the bar starts) it asks GitHub's latest-release endpoint for this repository
  (`api.github.com/repos/elemri/watameen-omarchy/releases/latest`) with `/usr/bin/curl`, to show the new-version dot.
  GitHub sees one request a day with your network address and no reading. The request carries no cookie, account or
  identifier beyond a fixed `User-Agent`. The request is limited to 256 KiB and ten seconds, with a twelve-second
  deadline in the bar. Only the release's tag, its exact commit and whether GitHub has locked it against changes are used
  from a successful response; a release without a locked, exact commit is not offered. When the new-version dot is
  showing, pressing the bar icon runs `setup` in Omarchy's terminal to update Watameen; otherwise pressing it when
  Watameen is not running opens the release page.
- By default Watameen answers on your computer: highlights, screenshots and its local history stay there.
- Checks and questions are off until you add your own key for the AI you choose (Anthropic, OpenAI or Google) with `watameen setup`, or choose a Claude or Codex sign-in there (Gemini has keys only, and only a Codex sign-in looks words up), and say yes to them. A key is billed through the provider's API; a sign-in uses your plan's allowance. Google's free API tier and consumer plans may use what is sent to improve models under your settings with them.
  A check sends the word, the draft answer and at most one known sentence around it, never the screenshot, page,
  window title or history; a follow-up question also sends your question.
- Checking a meaning on the web is a separate yes. It sends only the word and its language to your chosen AI's company, whose search
  partners may receive the query; only dictionary sites on Watameen's list are used.
- Feedback with the F key is off until you turn it on. Each comment then sends your words, the highlight and the answer
  on the card, and the Watameen version, desktop and language, to a Cloudflare Worker that files them as an issue in
  the author's private GitHub repository. On Ask the highlight is empty, even for older queued comments. The answer
  is attached and may quote the question, but the question itself is not attached. Cloudflare's rate limit sees your network address.

## License

The bar plugin and setup script in this repository are under the MIT license in [LICENSE](LICENSE). Watameen itself, the
archive on the release page, is proprietary and comes under the `TERMS.txt` inside that archive; the MIT license does
not cover it.

The wallpaper in [preview.gif](preview.gif), [post.mp4](post.mp4) and [stills/moon.png](stills/moon.png) is from the
Jade Horse theme for Omarchy, used under its [MIT notice](THIRD-PARTY-NOTICES.md). The windows, documents and answers
drawn over it are an illustration.
