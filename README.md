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

存在 `pyproject.toml` 和 `tests/` 時，共用 CI 用 [pytest-cov](https://pytest-cov.readthedocs.io/en/latest/) 跑測試並量覆蓋率（測試有沒有跑到那一行）。PR 再用 [diff-cover](https://github.com/Bachmann1234/diff_cover) 只算改到的行，低於 80% 就擋。只改文件的 PR 沒有可量的行，會通過。

沒有任何測試 import 的檔案也算進去（`--cov=.`）。整個 repo 的覆蓋率門檻（`fail_under`、`--cov-fail-under`）在這一步不生效，只看改到的行；要擋整體門檻就在 repo 自己的工作跑。

repo 沒有自己的 coverage 設定時，CI 另外給這兩項：

- [`patch = subprocess`](https://coverage.readthedocs.io/en/latest/subprocess.html)：測試另外開的程式也量得到。
- [`include_namespace_packages = true`](https://coverage.readthedocs.io/en/latest/config.html#report-include-namespace-packages)：沒有 `__init__.py` 的資料夾也算。

repo 一旦有自己的 coverage 設定（`.coveragerc`、`.coveragerc.toml`，或 `pyproject.toml`／`setup.cfg`／`tox.ini` 裡的 coverage 段落），CI 只讀 repo 的，上面兩項要自己寫進去。
