# LOK iOS Starter

這是 LOK 布告欄的 iOS 原始碼起始包，包含兩個獨立 App target：

- **LOK**：公開公告閱讀端，Bundle ID `app.pig365.LOK`
- **LOKAdmin**：公告管理端，Bundle ID `app.pig365.LOKadmin`

Firebase Realtime Database：
`https://app-pig365-lokapp-default-rtdb.firebaseio.com/`

## 目前包含
- SwiftUI 公告列表與公告內容畫面
- 管理端新增、編輯、刪除公告介面
- Firebase Realtime Database 即時監聽與資料模型
- XcodeGen 專案描述檔
- GitHub Actions 建置工作流程範本

## 重要：免登入不等於安全
管理端目前設計為免登入操作介面，但**不可把 Firebase Realtime Database 的 write 權限設成公開**。如果資料庫允許任何未登入者寫入，任何人都能繞過 App 直接修改或刪除公告。

因此本包不會替你開啟公開寫入。管理端的寫入功能需要接上受保護的伺服器端 API（例如 Cloud Functions，搭配管理端專用授權／App Check 與伺服器端驗證）後才能正式啟用。公開公告讀取則可依需求開放。

## Firebase 設定
1. 在 Firebase 專案新增兩個 iOS App，Bundle ID 分別使用：
   - `app.pig365.LOK`
   - `app.pig365.LOKadmin`
2. 下載各自的 `GoogleService-Info.plist`。
3. 將兩份 plist 分別放入：
   - `LOK/GoogleService-Info.plist`
   - `LOKAdmin/GoogleService-Info.plist`
4. `project.yml` 已設定 Firebase iOS SDK 套件依賴。

## 建立 Xcode 專案
需要 macOS、Xcode、XcodeGen：
```bash
brew install xcodegen
xcodegen generate
open LOK.xcodeproj
```

## GitHub Actions
`.github/workflows/build-ios.yml` 提供建置範本。未設定 Apple 簽署憑證時，不能產生可直接安裝到 iPhone 的正式簽署 IPA。要發布 IPA，仍需有效的 Apple Development/Distribution 憑證與 provisioning profile。

## 資料結構
```text
announcements/
  {announcementID}/
    title
    content
    createdAt
    updatedAt
```

資料庫 URL 已填入 `Shared/LOKConfig.swift`。
