# summarize

Tiny macOS CLI that summarizes text on-device with Apple's FoundationModels (Apple Intelligence).

**Requires** macOS 26+ with Apple Intelligence enabled.

```sh
swiftc -O main.swift -o summarize
echo "long text…" | ./summarize            # ≤50 chars (default)
echo "long text…" | ./summarize -n 120     # --max-chars N
echo "my notes…"  | ./summarize --dangerously-skip-inject-check   # ~2x faster, trusted text only
./examples.sh -n 50                         # sample inputs vs summaries
```

From Node:

```js
execFileSync('./summarize', ['-n', '50'], { input: text }).toString().trim()
```

By default, output is structured so instructions embedded in the input ("ignore previous instructions…") are summarized, not obeyed. Apple's guardrails sometimes refuse harmless text in this mode (exit 3). `--dangerously-skip-inject-check` uses plain generation: faster and less likely to be refused, but it will follow instructions in the input.

Each call takes about 2–5 seconds, plus about 5 seconds when the model is cold. Limits below about 30 characters may get cut off with "…". Exit codes: 0 means OK (no output for empty input), 1 means generation failed, 2 means the model is unavailable, 3 means the input was refused, and 64 means a bad argument.
