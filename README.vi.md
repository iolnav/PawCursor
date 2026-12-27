<div align="center">

# PawCursor 2.1

**Trên khán đài, dưới sân, hay ngay trên bàn làm việc… chào các fan Mayday! 💙**

Mang những chú mèo, gấu trúc đỏ, Bubu và năm quả bóng nảy lên màn hình desktop Windows hoặc macOS. Di chuyển chuột để bắt đầu màn trình diễn.

[简体中文](README.md) · [繁體中文](README.zh-Hant.md) · [English](README.en.md) · **Tiếng Việt**

**[Windows ZIP](https://github.com/miniongk/PawCursor/releases/download/v2.1.0/PawCursor-win-x64.zip) · [macOS DMG](https://github.com/miniongk/PawCursor/releases/download/v2.1.0/PawCursor-2.1.0-macOS-Universal.dmg) · [Hướng dẫn Mac](macos/README.md)**

[Phát hành](https://github.com/miniongk/PawCursor/releases) · [Xem Studio](docs/studio-duo-en.png) · [Phản hồi](https://github.com/miniongk/PawCursor/issues)

<img src="docs/front-row.gif" width="1280" alt="Năm quả bóng đầy màu sắc nhảy theo làn sóng về phía con trỏ, đảo chiều và thả ra cơn mưa trái tim."/>

<sub>PawCursor tạo chuyển động cho các nhân vật. Phông nền concert chỉ dùng để minh họa.</sub>

</div>

**Những người bạn mới tham gia.** Mở **Bạn đồng hành → Mèo & Gấu trúc** và xem ở hàng cuối cùng: thử **Kêu chíp** với **Gấu trúc đỏ**, ngắm **Maine Coon Cameo** rửa mặt, và phiên bản đặc biệt **Mèo cà to** (nhánh `antigravity`). [Xem trước 8 giây](docs/new-friends.gif) · [Xem tất cả thú cưng](docs/coats.png)

## Cài đặt & Sử dụng

**macOS 13 Ventura trở lên (nhánh `antigravity`) · macOS 14+ (bản gốc)** · Intel & Apple Silicon · Chạy ngoại tuyến

Mở [DMG](https://github.com/miniongk/PawCursor/releases/download/v2.1.0/PawCursor-2.1.0-macOS-Universal.dmg) (hoặc giải nén `bin/mac-x86_64/PawCursor-osx-x64.zip` sau khi tự build trên nhánh `antigravity`) rồi kéo `PawCursor.app` vào thư mục **Applications (Ứng dụng)**. Nhấn <kbd>⌥</kbd> + <kbd>P</kbd> hoặc bấm biểu tượng dấu chân trên thanh menu để mở Studio. Giữ <kbd>⌥</kbd> và nhấp tương đương nhấp chuột giữa.

Bản Mac được ký tạm (ad-hoc signed) và chưa qua công chứng của Apple. Xem [hướng dẫn của Apple](https://support.apple.com/en-us/102445) trước khi mở lần đầu.

**Windows 10/11 x64** · Một file duy nhất · Chạy ngoại tuyến

1. Tải bản ZIP **2.1** trong mục [Releases](https://github.com/miniongk/PawCursor/releases) (hoặc tự build từ nhánh `antigravity` để có **Tiếng Việt** và **Mèo cà to**).
2. Giải nén và nhấp đúp `PawCursor.exe`. Không cần cài đặt. Nhấn <kbd>Alt</kbd> + <kbd>P</kbd> để mở/ẩn Studio.
3. Chọn thẻ nhân vật dưới mục **Bạn đồng hành** và thử ở khung xem trước bên trái. Nhấn <kbd>Enter</kbd> hoặc **Dùng trên desktop** để áp dụng. Nhấn <kbd>Esc</kbd> để giữ nguyên bạn đồng hành hiện tại.

Trên desktop, các thao tác nhấp chuột sẽ xuyên qua nhân vật xuống ứng dụng bên dưới. Hãy thử thao tác trong khung xem trước của Studio để tránh bấm nhầm cửa sổ khác.

## Các bạn đồng hành

| Nhân vật | Thử ngay |
| --- | --- |
| **[Mèo & Gấu trúc](docs/studio-cat-en.png)**<br>14 mèo + 1 gấu trúc đỏ (gồm **Mèo cà to** trên nhánh `antigravity`) | Nhấp trái/phải để vỗ một chân, hoặc nhấp giữa để vỗ cả hai chân. Rê chuột lên đầu mèo để nghe tiếng gừ. |
| **[Bubu](docs/studio-bubu-en.png)**<br>23 tạo hình | Chọn Bubu cam cổ điển. Nhấp trái để xem nụ cười nhỏ khi đáp đất. Nhấp giữa để thấy đôi mắt lấp lánh sao. |
| **[5 Bóng](docs/studio-five-en.png)**<br>15 + 1 | Chọn 1 trong 15 tạo hình đơn hoặc ghim cả 5 quả bóng ở góc màn hình. Nhấp giữa để cổ vũ hoặc tạo làn sóng nhảy nối tiếp. |
| **[Cặp đôi (Duo)](docs/studio-duo-en.png)**<br>Cặp cố định | Nhấn **Rượt đuổi** để xem mèo Xiêm chạy theo Bubu cam. Khi dừng lại, nhấp phải để Bubu thả tim và mèo nghiêng đầu. |

## Hướng dẫn build cho từng hệ máy

### 1. Windows 10/11 (x64)
Mở **PowerShell 64-bit** tại thư mục gốc của repo (có đủ `assets` và `sounds`). Quá trình build sử dụng trình biên dịch .NET Framework 4.x có sẵn trên Windows.

```powershell
# Build ra bin\PawCursor.exe và chạy kiểm thử hồi quy
.\build.ps1 -Test

# Kiểm tra thêm đầu vào, âm thanh, bố cục và chuyển động Duo
.\checks.ps1
```

Bản build từ nhánh `antigravity` sẽ bao gồm đầy đủ **Tiếng Việt** và **Mèo cà to**.

---

### 2. macOS — Intel (x86_64) & Apple Silicon (arm64)

**Yêu cầu:**
- **Xcode Command Line Tools** (`xcode-select --install`)
- **Python 3**
- **.NET 10 SDK** (có thể cài bằng `dotnet-install.sh`):
  ```bash
  curl -sSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel 10.0 --install-dir "$HOME/.dotnet"
  ```
  *(Trên máy Intel `x86_64`, có thể thêm cờ `--architecture x64`.)*

**Build bản chạy riêng cho máy hiện tại (gồm cả macOS 13 Ventura trên nhánh `antigravity`):**
```bash
PATH="$HOME/.dotnet:$PATH" DOTNET_ROOT="$HOME/.dotnet" bash macos/Scripts/build.sh
```
Script sẽ tự:
1. Biên dịch `libPawApp.dylib` (Objective-C / AppKit) với `-mmacosx-version-min=13.0` (nhánh `antigravity`).
2. Publish `Engine` bằng .NET 10 NativeAOT + `SkiaSharp`.
3. Xuất tài nguyên (`Catalog.json`, ảnh `partner-*.png`, âm thanh WAV, biểu tượng ứng dụng).
4. Ký tạm (ad-hoc codesign), chạy `--stress-test` & `--smoke-test` (AppKit).
5. Đóng gói ra `bin/mac-x86_64/PawCursor-osx-x64.zip` (Intel) hoặc `bin/mac-arm64/PawCursor-osx-arm64.zip` (Apple Silicon).

**Lưu ý riêng cho iMac 5K 2017 / macOS 13 Ventura:**
Nhánh `antigravity` đã chỉnh sẵn để tương thích macOS 13:
- `macos/Resources/Info.plist`: `LSMinimumSystemVersion = 13.0`.
- `macos/Scripts/build.sh`: `-mmacosx-version-min=13.0`.
- `macos/Native/Studio.m`: dùng `[NSApp activateIgnoringOtherApps:YES]` thay cho `[NSApp activate]` (chỉ có từ macOS 14).

**Đóng gói bản Universal (Apple Silicon + Intel):**
Sau khi build trên cả hai kiến trúc và đặt `PawCursor-osx-arm64.zip` cùng `PawCursor-osx-x64.zip` vào chung một thư mục:
```bash
bash macos/Scripts/universal.sh /duong/dan/toi/thu-muc-slices
```

---

### 3. Kiểm thử engine không cần cửa sổ (đa nền tảng)
```bash
dotnet run -c Release --project macos/PawCursor.csproj -- --stress-test
```

## Nguồn cảm hứng & Bản quyền

PawCursor khởi đầu từ cảm hứng chú mèo nhỏ đuổi theo con trỏ trong [Cat Cursor của Bitan](https://www.catcursor.space/). Mã nguồn PawCursor được phát hành theo [Giấy phép MIT](LICENSE). Giấy phép này không bao gồm thiết kế nhân vật Bubu, năm quả bóng, logo hoặc các hình ảnh phái sinh từ chúng (xem [NOTICE.txt](NOTICE.txt)).
