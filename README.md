# GongYuanCaiJi default community health files

This repository stores account-level GitHub default community health files
and the shared CI reusable workflow `.github/workflows/ci.yml`
(new repos get the caller from `GongYuanCaiJi/repo-template`).

## 草稿 PR 不跑共用 CI

呼叫共用 CI 的那個工作要自己加 `if: github.event_name != 'pull_request' || !github.event.pull_request.draft`，並讓 `pull_request` 的 `types` 含 `ready_for_review`。判斷不能放在這個共用 workflow 裡：GitHub 把「被條件跳過的工作」記成成功，草稿期間會留下一筆成功的 `ci / ci`，設了必過的 repo 轉正式後可以在真 CI 開始前合併。放在呼叫端，草稿期間只留下名為 `ci` 的跳過紀錄，必過的 `ci / ci` 維持等待中。`GongYuanCaiJi/repo-baseline` 的每日對帳會替沒有這行的呼叫檔開草稿 PR。
