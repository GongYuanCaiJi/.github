# GongYuanCaiJi default community health files

This repository stores account-level GitHub default community health files
and the shared CI reusable workflow `.github/workflows/ci.yml`
(new repos get the caller from `GongYuanCaiJi/repo-template`).

## 共用 CI 的提醒型檢查

只在 PR 上跑、只看 PR 改到的程式，結果以註解標在 PR 的「Files changed」和檢查頁；**不會讓檢查失敗、不擋合併**。

| 檢查 | 工具 | 範圍 |
|---|---|---|
| 型別檢查 | Python 用 mypy、TypeScript 用 tsc | PR 改到的檔案（有 `pyproject.toml` / `tsconfig.json` 才跑） |
| mutation testing（把程式改壞一處，看測試抓不抓得到） | Python 用 mutmut、JS/TS 用 Stryker | PR 改到的檔案；只標改到的行（有測試、`tests: true` 才跑） |

呼叫端用 `typecheck: false`、`mutation: false` 可個別關掉。
