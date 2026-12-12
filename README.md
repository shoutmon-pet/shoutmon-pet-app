# 咆哮獸寵物（Shoutmon Pet）

阿森專屬嘅原生 iOS 寵物 App。咆哮獸會喺 App 入面無框企喺度陪你：凌厲眼神、眨眼、尾巴輕輕搖，唔會唞大氣。撳佢，佢會跳起同你講熱血說話，上面有漫畫對話雲。

功能：

- **撳咆哮獸**：跳起動畫 + 隨機一句熱血廣東話說話。
- **同我傾偈**：打開郵件寫俾 `shoutmon@muse.ai`（標題自動填「咆哮獸指令」），回覆會喺 Muse 聊天室出現，唔使開郵件等。
- **俾截圖我睇**：喺相簿揀一張截圖預覽，再 send 去 Muse 聊天室，咆哮獸會幫你解釋或者翻譯。留意：呢個 App 本身未連到 Muse 個腦，唔會自己分析張圖。
- **今日狀態**：對話雲顯示日期、時間問候同手機電量。

## 誠實講返限制

- 呢個係原生 App，但 iOS 系統唔俾任何 App 將角色疊喺其他 App 上面，所以咆哮獸只會喺呢個 App 入面陪你，唔會跟住你去 WhatsApp 或者 Instagram。
- 呢個 App 讀唔到你嘅 WhatsApp 訊息，亦唔會自己彈通知。重要訊息提示要靠其他方法（例如 iOS 捷徑自動化），唔喺呢個 App 入面。
- App 未上架 App Store，要用下面嘅側載（sideload）方法安裝。

## 點樣攞到安裝檔（.ipa）

呢個專案唔使 Mac 都編譯到：GitHub Actions 會用雲端 Mac 自動編譯。

1. 將呢個專案放上 GitHub 儲存庫（repository）。
2. 每次 push 去 `main` 分支，或者喺 GitHub 頁面撳 **Actions → Build unsigned IPA → Run workflow**，就會自動編譯。
3. 編譯成功之後，入返嗰次 workflow run，拉到最底 **Artifacts**，下載 **shoutmon-pet-unsigned-ipa**。
4. 解壓下載返嚟嘅 zip，入面就係 `ShoutmonPet-unsigned.ipa`。

呢個 .ipa 係未簽名嘅，係正常嘅——安裝嗰陣會用你自己嘅 Apple ID 簽名。

## 點樣喺 Windows 裝落 iPhone（免費 Apple ID）

用 AltStore 或者 Sideloadly，兩個都免費、都喺 Windows 行到。以下以 AltStore 為例，佢可以經 Wi-Fi 自動續期，唔使每星期插線：

1. 喺 Windows 下載安裝 AltServer（altstore.io），同埋 Apple 官方版 iTunes 同 iCloud for Windows（唔好用 Microsoft Store 版，驅動會出問題）。
2. 用 USB 線插住 iPhone，解鎖，撳「信任」。
3. 喺 Windows 右下角系統匣撳 AltServer 圖示 → **Install AltStore** → 揀你部 iPhone → 登入你嘅 Apple ID（免費帳戶就得，唔使俾錢參加開發者計劃；如果開咗雙重認證，要用 app 專用密碼）。
4. iPhone 主畫面會出現 AltStore。第一次開之前，去 **設定 → 一般 → VPN 與裝置管理**，撳你個 Apple ID，再撳「信任」。
5. 將 `ShoutmonPet-unsigned.ipa` 傳去 iPhone（AirDrop、電郵或者存入「檔案」App 都得）。
6. 開 AltStore → **My Apps** → 左上角 **+** → 揀個 .ipa 檔，等佢安裝完成。
7. 主畫面就會出現「咆哮獸寵物」，撳開就玩得。

Sideloadly 做法差唔多：Windows 開 Sideloadly，插住 iPhone，將 .ipa 拖入去，入 Apple ID，撳 Start。

## 每星期要續期（重要）

免費 Apple ID 簽名嘅 App **7 日之後會過期，開唔到**。呢個係 Apple 嘅限制，唔係 App 壞咗。

- 用 AltStore：保持 Windows 部 AltServer 開住、手機同電腦同一個 Wi-Fi，AltStore 會自動續期；或者自己入 AltStore 撳 **Refresh**。
- 用 Sideloadly：插線再行一次安裝就得，資料唔會唔見。
- 免費 Apple ID 最多同時裝 **3 個**側載 App（AltStore 本身都計一個）。
- 唔想每星期續期，可以俾 Apple 開發者年費（US$99/年），用 TestFlight 安裝，版本有效期 90 日。

## 技術資料

- SwiftUI，iOS 17 或以上，冇第三方套件。
- Bundle ID：`com.ahsen.shoutmonpet`
- 專案用 XcodeGen 生成（`project.yml`），唔使提交 `.xcodeproj`；本機有 Mac 嘅話，裝咗 XcodeGen 之後行 `xcodegen generate` 就開到。
- 待機動畫：`ShoutmonPet/Resources/shoutmon-idle.mp4`，用 AVPlayerLooper 無縫循環，靜音播放。
- 角色圖：45° 原圖，凌厲眼神，冇呼吸動作（只眨眼同搖尾）。
