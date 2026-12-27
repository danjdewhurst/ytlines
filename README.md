# ytlines

Print a YouTube transcript from a video ID. Written in [Blood](https://github.com/anomalyco/blood).

```sh
ytlines jNQXAC9IVRw
ytlines jNQXAC9IVRw > transcript.txt
```

## Install on macOS

Install [Blood](https://github.com/anomalyco/blood#get-started) and put `blood` on your PATH.
The project pins Blood 0.0.24. You also need Xcode Command Line Tools.

```sh
git clone https://github.com/danjdewhurst/ytlines.git
cd ytlines
blood pkg fetch
blood build --release -o ytlines
mkdir -p ~/.local/bin
install -m 755 ytlines ~/.local/bin/ytlines
```

Make sure `~/.local/bin` is on your PATH. The binary uses Blood’s HTTP and TLS libraries. It requires no external downloader or JavaScript runtime.

## Usage

```text
ytlines VIDEO_ID [LANG]
```

Use the 11-character ID after `v=` in a YouTube watch URL. The optional language code defaults to `en`. For example, use `ytlines iG9CE55wbtY es` for Spanish.

ytlines requests the video’s caption tracks from YouTube’s undocumented player endpoint. It selects a published track in the requested language when available, then falls back to automatic captions in that language. For videos of 30 minutes or more, it tries compact SRV1 captions first. It uses JSON3 for shorter videos, unknown durations, or when the compact response fails or contains no usable captions. It prints one line per non-empty cue. A cue can span part of a sentence. The app does not download video or transcribe audio.

Repeat requests can use a saved transcript for 15 minutes. To fetch current captions without reading or writing the cache, run:

```sh
YTLINES_NO_CACHE=1 ytlines jNQXAC9IVRw
```

The cache stores video IDs, language codes and transcripts in plain text under `$XDG_CACHE_HOME/ytlines` (normally `~/.cache/ytlines`). Each file is readable only by its owner. The cache holds up to 64 entries of up to 4 MiB each. Entries can replace one another before expiry. Expired files stay on disk until replaced or removed. Delete the directory to clear them.

This is experimental. YouTube can change its player interface or restrict access. The [Blood HTTP library](https://github.com/anomalyco/blood/tree/v0.0.24/pkg/http) uses pre-alpha, unaudited TLS. Its authors advise against production use.

The transcript goes to stdout. Diagnostics go to stderr. Exit codes are 0 for success, 1 for retrieval or caption errors, and 2 for invalid arguments. YouTube may restrict access or omit a requested track.

## Development

```sh
blood test
blood check
blood lint
```

The tests run offline. To check live retrieval, run `blood run -- jNQXAC9IVRw`.

## License

[MIT](LICENSE)
