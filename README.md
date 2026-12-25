# GongYuanCaiJi default community health files

This repository stores account-level GitHub default community health files
and the shared CI reusable workflow `.github/workflows/ci.yml`
(new repos get the caller from `GongYuanCaiJi/repo-template`).

## 草稿 PR 不跑共用 CI

呼叫共用 CI 的那個工作要自己加 `if: github.event_name != 'pull_request' || !github.event.pull_request.draft`，並讓 `pull_request` 的 `types` 含 `ready_for_review`。判斷不能放在這個共用 workflow 裡：GitHub 把「被條件跳過的工作」記成成功，草稿期間會留下一筆成功的 `ci / ci`，設了必過的 repo 轉正式後可以在真 CI 開始前合併。放在呼叫端，草稿期間只留下名為 `ci` 的跳過紀錄，必過的 `ci / ci` 維持等待中。`GongYuanCaiJi/repo-baseline` 的每日對帳會替沒有這行的呼叫檔開草稿 PR。

## 型別檢查（擋合併）

共用 CI 的必過工作會自動對有設定檔的專案執行靜態型別檢查，有錯即失敗並擋下合併：

- **Python**：存在 `pyproject.toml` 且有 `.py` / `.pyi` 檔時，執行 `uv run --frozen --with mypy==2.4.1 mypy .`（並快取 `.mypy_cache`）。既有專案若需分批補齊型別，依 [mypy 官方 existing codebase 指南](https://mypy.readthedocs.io/en/stable/existing_code.html) 在 `pyproject.toml` 的 `[tool.mypy]` 設定。
- **TypeScript**：存在 `package.json` 與 `tsconfig.json` 時，執行 `npx --no-install tsc --noEmit`（需在 `devDependencies` 安裝 `typescript`）。

## 改到的行要有測試（擋合併）

存在 `pyproject.toml` 和 `tests/` 時，共用 CI 用 [pytest-cov](https://pytest-cov.readthedocs.io/en/latest/) 跑測試並量覆蓋率（測試有沒有跑到那一行）。PR 再用 [diff-cover](https://github.com/Bachmann1234/diff_cover) 只算改到的行，低於 80% 就擋。`tests/` 資料夾和 `conftest.py` 不算進 80%。只改文件的 PR 沒有可量的行，會通過。呼叫檔設 `tests: false`（repo 自己跑測試）時，這一道整個不跑。

量哪些檔、怎麼量，CI 只讀 repo 自己的 [coverage 設定](https://coverage.readthedocs.io/en/latest/config.html)。新 repo 由 `GongYuanCaiJi/repo-template` 給 `.coveragerc`；沒有設定的舊 repo，沒被任何測試 import 的新檔不會算到，測試另外開的程式也量不到，照範本說明補上。repo 自己設的整體門檻（`fail_under`）照常生效。

## 測試同時跑

呼叫檔設 `parallel-tests: true`，共用 CI 用 [pytest-xdist](https://pytest-xdist.readthedocs.io/) 把測試分給多個處理器同時跑，最多 16 份。預設關，舊 repo 不受影響；新的 Python repo 由 `GongYuanCaiJi/repo-template` 預設打開。

## x99 上的工具只下載一次

x99 的 runner 把 uv、pre-commit 和 action 的下載留在主機上共用（設定在 dotfiles 的 `dot_config/x99-runner/`），所以 pre-commit 那步的 GitHub 快取只在 GitHub 的主機上用。
