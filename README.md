# Watameen for Omarchy

![A puzzled reader asks “What does that even mean?!!” Below, a river bank is the river’s edge, and the bank that approved a loan is the lender.](preview.png)

![Super+D explains bank beside a river, then in a loan. In a PDF about the Moon, a second check corrects a wrong first answer when Enter is pressed. A box drawn around a diagram gets an explanation, D adds detail, and Tab opens a follow-up question answered with a coin experiment.](preview.gif)

<sub>An illustration, not a recording: the sentences and answers were written to show the idea. Real answers come from a
model and can be wrong. [Same animation as MP4](post.mp4).</sub>

Ask “What does this mean?” anywhere with Super+D. Highlight a word or phrase on a website, in a PDF or in any app, then press the shortcut. Watameen explains it in context so you can quickly grasp difficult ideas without losing your place. For a screenshot, press Super+D with nothing selected and draw a box around the part you want explained.

## Before you install

- **Watameen is a separate download.** This repository is its bar widget, which is optional and only shows Watameen's
  status. The widget alone cannot answer anything; [Install](#install) below gets Watameen itself.
- **Computer:** x86-64 Omarchy and a GPU that runs CUDA 12.8 (NVIDIA) or Vulkan. [Dependencies](#dependencies) lists
  the rest.
- **Model:** the installer uses a local model you already have (Ollama, LM Studio, llama.cpp or a GGUF file). If it
  finds none, it downloads one of about 4.2 to 4.4 GB.
- **Screenshots** need a model that understands pictures.

## Install

Review the installer before you run it: the [0.1.0 installer](https://github.com/elemri/watameen-omarchy/tree/main/review/v0.1.0)
and the [0.1.1 installer with its download limits and terms](https://github.com/elemri/watameen-omarchy/tree/main/review/v0.1.1).
The 0.1.1 limits and terms apply only to an archive named 0.1.1; the install block below names the archive it checks.

Run these lines in a terminal inside your Hyprland session on x86-64 Omarchy. The second line checks the download
against the SHA-256 printed here and stops everything after it if they differ:

```bash
curl -fLO https://github.com/elemri/watameen-omarchy/releases/download/v0.1.1/watameen-0.1.1-omarchy-x86_64.tar.gz &&
echo "dc781adb63154f58c5c3de0c228e22462808221113df6c918f0fac7962c1d529  watameen-0.1.1-omarchy-x86_64.tar.gz" | sha256sum -c - &&
tar -xzf watameen-0.1.1-omarchy-x86_64.tar.gz &&
cd watameen-0.1.1-omarchy-x86_64 &&
./install
```

`./install` needs no sudo. It first looks for a model already on your computer; if it finds none, it downloads one
(about 4.2 to 4.4 GB) and checks it by SHA-256. It adds the Super+D binding (Super+Alt+D when Super+D is taken) and
starts Watameen. Keep the extracted folder: it is how you remove Watameen later.

## Privacy

- Highlights, screenshots and answers stay on your computer by default. There is no account, analytics or tracking.
- Checks and web lookups are off until you add your own key for the AI you choose (Claude, Codex or Gemini), or agree in `watameen setup` to its `claude` or `codex` sign-in (checks and questions; lookup only with Codex), and say yes. A key is billed by its provider's API; a sign-in uses your plan's allowance. They never send the screenshot, page, window title or history.
- Feedback with the F key is off until you turn it on, and sends only the comment you write, the highlight and the answer on the card.
- The only other requests are downloads (GitHub and Hugging Face) and, from the widget, one GitHub request a day for the new-version dot.

The full list is section 5 of `TERMS.txt` in the archive, repeated under [Privacy in full](#privacy-in-full).

## For coding agents

Run these in a terminal inside the user's Hyprland session. No sudo is needed; do not add it.

1. Before you start, ask the user one question that covers everything: may you download Watameen and its suggested local model (about 4.4 GB, or a model already on the computer), do they accept the [terms](https://github.com/elemri/watameen-omarchy/blob/main/review/v0.1.1/TERMS.txt), and may you add the bar widget, which Omarchy runs without a sandbox? If they want a different model, have them run `./install` themselves.
2. After a yes, run the install block above with its last line changed to `printf '\n' | ./install`. This accepts the suggested model; without any input `./install` stops. Stop if `sha256sum -c` fails. The download can take several minutes, so run it in the background and write its output to a file.
3. It worked when the output ends with `Watameen: SUPER + D` and the exit code is 0. If it ends with `Cancelled.`, Super+D is already taken: have the user run `./install` in a terminal and answer its questions.
4. Add the bar widget: `omarchy plugin add https://github.com/elemri/watameen-omarchy.git --enable --yes`.
5. Ask the user to test it: highlight a word with the mouse, leave the pointer on it and press Super+D.
6. Leave the menus to the user: `watameen settings`, `watameen models` and `watameen setup`. Never type or store a key for them. Do not run `watameen --help`; it starts Watameen instead of printing help.
7. Keep the extracted folder. To remove Watameen, run `./install --remove` in it, then `omarchy plugin remove io.github.elemri.watameen`.

## Install the widget

```bash
omarchy plugin add https://github.com/elemri/watameen-omarchy.git --enable
```

The widget does nothing on install or enable beyond reading whether a `watameend` process runs for your user and, once a
day, asking GitHub whether a newer release exists (see Privacy).

## Remove

- Widget: `omarchy plugin remove io.github.elemri.watameen`
- Watameen: from the extracted folder, run `./install --remove`. It stops Watameen and restores the bindings it
  changed. Your backups, settings and the downloaded model stay; delete `~/.local/share/watameen/omarchy-model` to
  remove the model too.

## Dependencies

- Widget: Omarchy's shell (Quickshell) and `pgrep` from procps-ng, both part of Omarchy.
- Watameen: Python 3.12 or later, GTK 4.14 or later, gtk4-layer-shell, wl-clipboard, grim, slurp, curl and a GPU
  that runs CUDA 12.8 (NVIDIA) or Vulkan. The model and its runtime are separate downloads under their publishers'
  licenses; `THIRD-PARTY.txt` in the archive lists the licenses of the components inside it.

## Privacy in full

- The widget sends no reading, highlight or setting anywhere. Every 15 seconds it runs `/usr/bin/pgrep` locally to see
  whether Watameen runs.
- Once a day (and once when the bar starts) it asks GitHub's latest-release endpoint for this repository
  (`api.github.com/repos/elemri/watameen-omarchy/releases/latest`) with `/usr/bin/curl`, to show the new-version dot.
  GitHub sees one request a day with your network address and no reading. The request carries no cookie, account or
  identifier beyond a fixed `User-Agent`; only the release's tag is read from the answer. It opens the release page
  only when you press the widget.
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

The widget in this repository is under the MIT license in [LICENSE](LICENSE). Watameen itself, the archive on the
release page, is proprietary and comes under the `TERMS.txt` inside that archive; the MIT license does not cover it.

The wallpaper in [preview.gif](preview.gif), [post.mp4](post.mp4) and [stills/moon.png](stills/moon.png) is from the
Jade Horse theme for Omarchy, used under its [MIT notice](THIRD-PARTY-NOTICES.md). The windows, documents and answers
drawn over it are an illustration.
