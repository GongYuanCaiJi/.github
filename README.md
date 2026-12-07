# GongYuanCaiJi default community health files

This repository stores account-level GitHub default community health files
and the shared CI reusable workflow `.github/workflows/ci.yml`
(new repos get the caller from `GongYuanCaiJi/repo-template`).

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
