# summarize

Tiny macOS CLI that summarizes text on-device with Apple's FoundationModels (Apple Intelligence).

**Requires** macOS 26+ with Apple Intelligence enabled.

```sh
swiftc -O main.swift -o summarize
echo "long text…" | ./summarize            # ≤50 chars (default)
echo "long text…" | ./summarize -n 120     # --max-chars N
./examples.sh -n 50                         # sample inputs vs summaries
```

From Node:

```js
execFileSync('./summarize', ['-n', '50'], { input: text }).toString().trim()
```

Each call takes about 4–15 seconds. Limits below about 30 characters may get cut off with "…". Exit codes: 0 means OK (no output for empty input), 1 means generation failed, 2 means the model is unavailable, and 64 means a bad argument.
