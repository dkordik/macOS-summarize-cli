# summarize

Tiny macOS CLI that summarizes text on-device with Apple's FoundationModels (Apple Intelligence).

**Requires** macOS 26+ with Apple Intelligence enabled.

Build:

```sh
./build.sh
```

From the shell:

```sh
echo "long text…" | ./summarize            # ≤50 chars (default)
echo "long text…" | ./summarize -n 120     # --max-chars N
./summarize --items -n 32 < order.txt      # one item per line, see below
./summarize --version                       # e.g. summarize build 7 (a1b2c3d)
./examples.sh -n 50                         # sample inputs vs summaries
```

From Node:

```js
execFileSync('./summarize', ['-n', '50'], { input: text }).toString().trim()
```

### Item lists

For a list of products or dishes, pass `--items` with one item per line. The model then names each item on its own, and the CLI merges repeats and fits the label to the length limit. Summarized as one block, the on-device model can get items wrong:

```sh
$ cat order.txt
Kleenex Ultra Soft Facial Tissue Cube Boxes (4 pk)
Kleenex Coconut Oil & Aloe Lotion Facial Tissues (4 pk)
Pure Life Distilled Water Jug (1 gal)
Fairlife Whole Milk (52 fl oz)

$ ./summarize -n 32 < order.txt
Kleenex, lotion, water, milk     # out of context, model thought "& Aloe Lotion" was a separate item

$ ./summarize --items -n 32 < order.txt
Tissues, water, milk
```

Brands, sizes and marketing names are dropped, repeats are merged ("Cobb salad" + "green salad" → "salads"), and items that don't fit are dropped with "…".

### Trusted input

For simplicity and speed, input is treated as trusted: instructions inside it may be followed, so don't pipe in untrusted text.

### Exit codes

| Code | Meaning |
|---|---|
| 0 | OK (empty input prints nothing) |
| 1 | Generation failed |
| 2 | Apple Intelligence unavailable |
| 64 | Bad argument |

Limits under about 30 characters may be cut off with "…".
