# GongYuanCaiJi default community health files

This repository stores account-level GitHub default community health files
and the shared CI reusable workflow `.github/workflows/ci.yml`
(new repos get the caller from `GongYuanCaiJi/repo-template`).

## 草稿 PR 不跑共用 CI

呼叫共用 CI 的那個工作要自己加 `if: github.event_name != 'pull_request' || !github.event.pull_request.draft`，並讓 `pull_request` 的 `types` 含 `ready_for_review`。判斷不能放在這個共用 workflow 裡：GitHub 把「被條件跳過的工作」記成成功，草稿期間會留下一筆成功的 `ci / ci`，設了必過的 repo 轉正式後可以在真 CI 開始前合併。放在呼叫端，草稿期間只留下名為 `ci` 的跳過紀錄，必過的 `ci / ci` 維持等待中。`GongYuanCaiJi/repo-baseline` 的每日對帳會替沒有這行的呼叫檔開草稿 PR。

## `ci / ci` 也等 repo 自己的檢查

每個 repo 只有一個必過檢查 `ci / ci`。有些 repo 另外跑自己的測試（例如 NewsLoop 的 `unittest`），要擋的那幾個名稱列在 `GongYuanCaiJi/repo-baseline` 的 `required-checks.tf`，Terraform 寫進該 repo 的 Actions 變數 `GG_PROJECT_CHECKS`。在 PR 上，`ci / ci` 最後幾步用現成的 [lewagon/wait-on-check-action](https://github.com/lewagon/wait-on-check-action) 一個名稱一步地等這些檢查跑完：

- 任何一個沒過，`ci / ci` 就失敗。每個名稱只看最新的那一筆：檢查名稱要取成不重複（GitHub 官方也這樣要求），兩個同名的檢查只會看比較晚開始的那個。
- 每一項都必須是 `success`。`skipped`、`neutral`、失敗或取消都不算通過。推廣採 GitHub 共用工作流版本標籤：合併進 `main` 前先把原 `main` 標為 `v1`、把嚴格版標為 `v2`，試辦專案先改指 `@v2` 驗證，不影響仍跟隨 `@main`／`@v1` 的既有專案；全數確認相容後再合併進 `main`。
- 清單上的名稱 5 分鐘內都沒出現，那一步（步驟名稱就是那個名稱）失敗，清單寫錯不會被放行。
- 每個名稱最多等 90 分鐘（jobsalvo-dev 的測試最久跑過 76 分鐘，它自己的上限是 90 分鐘）。
- 清單最多三個名稱（aha-moment-recorder 有三個）；超過時 `ci / ci` 會失敗，要在共用 CI 多加一步。

推送到預設分支時不等（有些 repo 的測試只在 PR 上跑）。

那個檢查偶爾失敗時，先重跑它，等它過了再重跑 `ci / ci` 就會過。

這一步要讀檢查結果，所以有清單的 repo，呼叫檔的 `permissions` 要加 `checks: read`；沒加的話 `ci / ci` 讀不到檢查結果而失敗。這個共用 workflow 自己不宣告權限，直接用呼叫端給的，免得沒有清單的 repo 也得加。

## 共用 CI 的提醒型檢查

PR 上多一個獨立的 job `ci / advisory`（不在 main 的必過檢查裡，所以不會擋合併、也不會拖垮 `ci / ci`）。它只看 PR 改到的程式，用 [reviewdog](https://github.com/reviewdog/reviewdog) 把結果過濾到 PR 改到的地方，以警告註解標在 PR 的「Files changed」和檢查頁。

| 檢查 | 工具 | 範圍 |
|---|---|---|
| 型別檢查 | Python 用 mypy、TypeScript 用 tsc | PR 改到的檔案（有 `pyproject.toml` / `tsconfig.json` 才跑） |
| mutation testing（把程式改壞一處，看測試抓不抓得到） | Python 用 mutmut、JS/TS 用 Stryker | 只跑 PR 改到的檔案，只標改到的行（有測試、`tests: true` 才跑） |

呼叫端用 `typecheck: false`、`mutation: false` 可個別關掉。

注意：
- 型別檢查標的是「PR 改到的檔案」裡的所有錯誤，包含那個檔案原本就有的；反過來，改了函式簽名而讓沒改到的呼叫端出錯，不會被標。
- GitHub 每個步驟最多顯示 10 則警告註解，超過的會被截掉。
- 工具版本（mypy、mutmut、Stryker、reviewdog、semgrep）寫在 workflow 裡，Dependabot 不會更新，要手動升。
