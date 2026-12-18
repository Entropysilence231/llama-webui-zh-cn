# llama.cpp WebUI Simplified Chinese Language Pack (New UI)

**English** | [简体中文](README.md)

Turn llama.cpp's **new WebUI** (the SvelteKit interface in `tools/ui`, 2026 edition, e.g. `b12232`) into Simplified Chinese. Also works with the [PrismML-eng/llama.cpp](https://github.com/PrismML-eng/llama.cpp) fork (e.g. `prism-b12232-f702476`).

**No frontend rebuild, no functional code changes**: we only do context-aware literal replacement in the official static UI's `bundle.*.js`, then generate a `webui-zh/` directory and mount it with `llama-server --path`. To go back to English, delete the folder and drop the flag.

![Chat UI](screenshots/ui-zh-chat.png)

| Home | Settings |
| --- | --- |
| ![Home](screenshots/ui-zh-home.png) | ![Settings](screenshots/ui-zh-settings.png) |

## Why this exists

- As of Nov 2026, the official llama.cpp WebUI has **no i18n**: issue [#30822](https://github.com/ggml-org/llama.cpp/issues/30822) is still a feature request, and PR [#19059](https://github.com/ggml-org/llama.cpp/pull/19059) (39 languages) was closed and only covered the old UI anyway.
- This project builds on the community patch [Yao-Shun-Ya/llama-webui-zh](https://github.com/Yao-Shun-Ya/llama-webui-zh) (a 496-string wordlist for `b11344`), adds **~150 strings introduced by the new UI**, and handles dynamic concatenations, `aria-label`/`title`/`placeholder`, page titles, plurals, etc.

## Features

- Covers: sidebar, chat page, message actions, stats, reasoning block, composer, tool-call hints
- All 7 Settings tabs: General / Display / Tools / Agent / Import & Export / Sampling & Penalties / Developer
- Models page, model picker, capability badges, sort hints, page titles, accessibility labels
- Self-destructing old Service Workers and cache clearing, to avoid the classic "I patched it but nothing changed"; ships a one-click fix page `reset.html`
- All extra strings live in `scripts/extra_zh.json` — edit a line, re-run the script, done

## Quick start

Prerequisites: you already have a working `llama-server` (upstream llama.cpp or the PrismML fork) and its WebUI opens at `http://127.0.0.1:8080`.

```bash
git clone https://github.com/Entropysilence231/llama-webui-zh-cn.git
cd llama-webui-zh-cn
./install.sh          # mirrors the stock UI from 127.0.0.1:8080, then generates webui-zh/

# restart llama-server with --path
llama-server -m /path/to/model.gguf -ngl 99 -fa on -c 32768 -np 1 \
  --host 127.0.0.1 --port 8080 \
  --path "$(pwd)/webui-zh"
```

Refresh the browser (first time: `Ctrl+Shift+R`) and the UI is in Chinese.

If the server is not on `127.0.0.1:8080`: `BASE_URL=http://127.0.0.1:8081 ./install.sh`.

On Windows you don't need bash: use `install.ps1` instead — see [Windows usage](#windows-usage) below.

## Manual steps (equivalent to install.sh)

```bash
# 1) Mirror the stock English UI from the running llama-server into webui-en/
BASE_URL=http://127.0.0.1:8080 python3 scripts/mirror_en.py

# 2) Generate webui-zh/ (the script auto-detects the current bundle hash)
python3 scripts/apply_zh.py

# 3) Mount it
llama-server ... --path "$PWD/webui-zh"
```

## Windows usage

On Windows, use PowerShell; the logic is exactly the same as the bash version (`install.sh` is for bash / WSL only).

Prerequisites: Windows 10/11 x64, Python 3 installed (`python --version` works), and `llama-server.exe` can start (either the official llama.cpp Windows build or the PrismML fork's `llama-prism-*-bin-win-vulkan-x64.zip` / `bin-win-hip-radeon-x64.zip`).

```powershell
cd D:\path\to\llama-webui-zh-cn

# 1) Start llama-server with the ENGLISH UI (no --path), confirm http://127.0.0.1:8080 opens

# 2) One step: mirror the stock UI + generate webui-zh\ (same as ./install.sh)
.\install.ps1
#    Server not on 8080: first $env:BASE_URL = "http://127.0.0.1:8081", then .\install.ps1
#    Blocked by execution policy: powershell -ExecutionPolicy Bypass -File .\install.ps1

# 3) Stop llama-server, restart it with the Chinese UI mounted (adjust paths; quote paths with spaces)
llama-server.exe -m D:\models\model.gguf -ngl 99 -fa on -c 32768 -np 1 `
  --host 127.0.0.1 --port 8080 `
  --path "D:\path\to\llama-webui-zh-cn\webui-zh"
```

Then open <http://127.0.0.1:8080>; first time use `Ctrl+Shift+R`, and if it is still English visit `/reset.html`.

Manual steps (equivalent to `install.ps1`):

```powershell
$env:BASE_URL = "http://127.0.0.1:8080"
$env:NO_PROXY = "127.0.0.1,localhost"   # if a system proxy is on, keep localhost requests out of it
python scripts\mirror_en.py
python scripts\apply_zh.py
```

> Tested on Windows x64: PrismML fork `prism-b12232-f702476` (Windows HIP/ROCm 7.2 build, AMD RX 7900 GRE) —
> `mirror_en.py` mirrored 59 files, `apply_zh.py` replaced 502 groups; after restarting with `--path` the page was `<html lang="zh-CN">` with a Chinese bundle.
> After upgrading the runtime, the re-localization flow is the same: start in English without `--path` → run `.\install.ps1` → add `--path` back.

## Directory layout

```
.
├── install.sh                 # Linux/macOS one step: mirror + generate
├── install.ps1                # Windows one step: mirror + generate
├── scripts/
│   ├── mirror_en.py           # fetch the stock static assets from the running llama-server
│   ├── apply_zh.py            # generate the zh-CN webui-zh/
│   ├── extra_zh.json          # extra wordlist (edit freely)
│   ├── reset.html             # one-click browser cache / Service Worker reset page
│   └── upstream_patch_b11344.py  # upstream wordlist (MIT, see file header)
├── screenshots/
├── THIRD_PARTY/               # third-party license texts
└── webui-en/ webui-zh/        # generated by install.* (gitignored)
```

## Upgrade / maintenance

Every llama.cpp release changes the frontend bundle filename hash, but the flow is self-adapting:

```bash
# 1) Update llama.cpp (upstream or PrismML fork)
# 2) Start llama-server without --path for now (the mirror source must be the English UI)
# 3) Re-mirror + regenerate:
./install.sh
#    Windows: .\install.ps1
# 4) Restart llama-server with --path again (unchanged)
```

> Note: `mirror_en.py` grabs the static assets from the **running** server, so the server must be in English (no `--path webui-zh`) when mirroring. If the Chinese pack is already mounted, the script aborts and tells you to drop `--path` first.

If a new build leaves a few strings in English, add them to `scripts/extra_zh.json` (key = English, value = Chinese) and run `python3 scripts/apply_zh.py` again.

## Browser cache / still English?

This WebUI is a PWA: the old English Service Worker caches the old `index.html` and `bundle`, so you can end up with a localized server but an English browser. Pages generated by this project include a self-unregistering SW script, so **once cleaned it stays clean**. Three ways to clean:

1. Open `http://127.0.0.1:8080/reset.html` (the bundled one-click fix page);
2. Try a private/incognito window;
3. Clear cookies + site data for the site (Firefox: lock icon → Clear cookies and site data; or `F12 → Storage → Service Workers → Unregister`), then `Ctrl+Shift+R`.

## Known limitations

- It only "translates": it depends on the official UI's static asset structure, so a big upstream UI change (component/route refactor) requires updating the wordlist.
- Model names, `MCP`, `JSON`, `token`, sampling parameter names (`top_k` etc.) and API field names stay in English — they are common technical terms and translating them would hurt usability.
- No functional code is modified, so strings delivered by the server or built into third-party components (e.g. KaTeX, Mermaid internals) are out of scope.
- Verified on `prism-b12232-f702476` (PrismML fork, new UI, light/dark themes) + Firefox / Chrome; Windows x64 also verified (see "Windows usage"). Other versions should work in principle, though the wordlist hit rate may differ (the script prints how many entries missed, which is normal).

## Credits & license

This project is a translation patch; it does not contain upstream code artifacts, models or UI bundles. Credits:

- **[Yao-Shun-Ya/llama-webui-zh](https://github.com/Yao-Shun-Ya/llama-webui-zh)** (MIT, Copyright (c) 2026 Yao-Shun-Ya): the wordlist in `scripts/upstream_patch_b11344.py` and the "bundle literal replacement + `--path` mount" idea come from that project; this repo adapts it to the new UI and extends the wordlist. License text: `THIRD_PARTY/llama-webui-zh-LICENSE`.
- **[ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp)** (MIT, Copyright (c) 2023-2026 The ggml authors): the WebUI being localized and its build outputs; this repo only does text replacement on the runtime static assets and does not modify or redistribute them.
- **[PrismML-eng/llama.cpp](https://github.com/PrismML-eng/llama.cpp)**: the fork used for validation (runtime for Ternary Bonsai 2.5 27B).
- Wordlist additions and adaptation: [@Entropysilence231](https://github.com/Entropysilence231).

The rest of this repository is released under the [MIT](LICENSE) license. Not affiliated with the projects or companies above.
