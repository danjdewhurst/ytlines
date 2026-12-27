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

ytlines requests the video’s caption tracks from YouTube’s undocumented player endpoint. It selects a published track in the requested language when available, then falls back to automatic captions in that language. It fetches JSON3 captions directly into memory and prints one line per non-empty cue. A cue can span part of a sentence. The app does not download video or transcribe audio.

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
