<p align="center">
  <img src="assets/ytlines.svg" alt="ytlines — YouTube captions in your terminal" width="100%">
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#cache">Cache</a> ·
  <a href="#development">Development</a> ·
  <a href="LICENSE">MIT</a>
</p>

**Turn a YouTube video ID into plain text.** Pipe the transcript to another command or save it to a file. One native binary, written in [Blood](https://github.com/anomalyco/blood). No API key, external downloader or JavaScript runtime required.

```console
$ ytlines jNQXAC9IVRw | sed -n '3,4p'
really really long trunks
and that's cool
```

## Install

**macOS 15+ and Linux · ARM64 and x86-64**

```sh
curl -fsSL https://github.com/danjdewhurst/ytlines/releases/latest/download/install.sh | sh
```

The [installer](install.sh) downloads the latest [release](https://github.com/danjdewhurst/ytlines/releases/latest), checks its SHA-256 digest and runs `--help` before replacing `~/.local/bin/ytlines`. Run the same command to update. You need curl and either `sha256sum` or `shasum`. Linux builds target Ubuntu 24.04 with glibc.

Add `~/.local/bin` to your `PATH` if needed. Try `ytlines jNQXAC9IVRw`.

<details>
<summary><strong>Build from source on macOS</strong></summary>

On **macOS with Apple silicon**, install the Xcode Command Line Tools and [Blood](https://github.com/anomalyco/blood#get-started). The project pins Blood `0.0.24`. Make sure `blood` is on your `PATH`.

```sh
git clone \
  https://github.com/danjdewhurst/ytlines
cd ytlines
blood pkg fetch
blood build --release -o ytlines
mkdir -p ~/.local/bin
install -m 755 ytlines ~/.local/bin/
```

</details>

## Usage

```text
ytlines VIDEO_ID [LANG]
```

Copy the 11 characters after `v=` in a YouTube watch URL. The language defaults to English (`en`).

```sh
# Save the transcript
ytlines jNQXAC9IVRw > transcript.txt

# Request Spanish captions
ytlines iG9CE55wbtY es

# Find lines that mention elephants
ytlines jNQXAC9IVRw | grep -i elephants
```

Each line contains one caption cue, which can be part of a sentence. The transcript goes to stdout. Diagnostics go to stderr.

| Exit code | Meaning |
| --- | --- |
| `0` | Transcript printed |
| `1` | Retrieval failed or no usable captions in that language |
| `2` | Invalid arguments |

<details>
<summary><strong>How does ytlines choose captions?</strong></summary>

ytlines looks for published captions in the requested language first, then automatic captions in that language. It reads existing captions without downloading the video or transcribing audio.

For videos of 30 minutes or more, ytlines requests compact SRV1 captions. It falls back to JSON3 if that request fails or the response contains no usable captions. Shorter videos and videos of unknown duration use JSON3 directly.

</details>

## Cache

ytlines reuses a saved transcript for up to **15 minutes**. Use this command to skip cache reads and writes.

```sh
YTLINES_NO_CACHE=1 ytlines jNQXAC9IVRw
```

<details>
<summary><strong>What stays on disk?</strong></summary>

The cache stores video IDs, language codes and transcripts in plain text under `$XDG_CACHE_HOME/ytlines`, normally `~/.cache/ytlines`. Files have owner-only permissions.

The cache holds up to 64 entries of up to 4 MiB each. Entries can replace one another before expiry. Expired files stay on disk until replaced or removed. Delete the cache directory to clear them.

</details>

## Development

Run the offline tests and static checks from the project directory.

```sh
blood test
blood check
blood lint
```

To test live retrieval, run `YTLINES_NO_CACHE=1 blood run -- jNQXAC9IVRw`.

> [!WARNING]
> This project is experimental. YouTube can change its undocumented player interface or restrict access. [Blood’s HTTP library](https://github.com/anomalyco/blood/tree/v0.0.24/pkg/http) uses pre-alpha, unaudited TLS. Its authors advise against production use.

Released under the [MIT licence](LICENSE).
