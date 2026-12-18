# summarize

Tiny macOS CLI that summarizes text on-device with Apple's FoundationModels (Apple Intelligence).

**Requires** macOS 26+ with Apple Intelligence enabled.

Build:

```sh
./build.sh                                  # bakes in git build number
```

From the shell:

```sh
echo "long text…" | ./summarize            # ≤50 chars (default)
echo "long text…" | ./summarize -n 120     # --max-chars N
./summarize --version                       # e.g. summarize build 7 (a1b2c3d)
./examples.sh -n 50                         # sample inputs vs summaries
```

From Node:

```js
execFileSync('./summarize', ['-n', '50'], { input: text }).toString().trim()
```

For simplicity and speed, input is treated as trusted: instructions inside it may be followed, so don't pipe in untrusted text.

### Exit codes

| Code | Meaning |
|---|---|
| 0 | OK (empty input prints nothing) |
| 1 | Generation failed |
| 2 | Apple Intelligence unavailable |
| 64 | Bad argument |

Limits under about 30 characters may be cut off with "…".
