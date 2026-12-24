# Sổ Thu Chi: hướng dẫn sử dụng và cập nhật

App là một PWA (Progressive Web App): một trang web cài được lên màn hình chính như ứng dụng thật,
mở toàn màn hình và dùng được khi không có mạng.

- **Địa chỉ app:** https://mr-dam8284.github.io/so-thu-chi/
- **Mã nguồn (GitHub):** https://github.com/Mr-Dam8284/so-thu-chi (nhánh `main`, GitHub Pages tự đăng)
- **Thư mục làm việc trên máy:** `D:\claude-anti\app tài chính`
- **Bản sao lưu:** `G:\My Drive\antigravity\app tài chính`

## Các file

| File | Vai trò |
|---|---|
| `index.html` | Toàn bộ app (giao diện + logic) |
| `manifest.webmanifest` | Tên app, biểu tượng, màu, chế độ toàn màn hình |
| `sw.js` | Service worker: lưu app vào máy để chạy offline. Chứa số phiên bản `VERSION` |
| `icons/` | Biểu tượng app |
| `deploy.ps1` | Script đưa bản mới lên GitHub (dùng GitHub CLI `gh`, không cần cài git) |
| `.claude/` | Cấu hình chạy thử trên máy, **không** đưa lên GitHub |

> Repository để chế độ công khai: ai cũng xem được **mã nguồn**, nhưng **dữ liệu thu chi của bạn
> không nằm trên đó**. Dữ liệu chỉ lưu trong máy / điện thoại của bạn.

## Cài lên điện thoại (một lần)

- **Android (Chrome):** mở địa chỉ app, vào **Cài đặt** của app, bấm **📲 Cài đặt ứng dụng**
  (hoặc menu ⋮ → *Cài đặt ứng dụng*).
- **iPhone / iPad (Safari):** mở địa chỉ app bằng **Safari**, bấm **Chia sẻ ↑**, chọn **Thêm vào MH chính**.
- Sau khi cài, luôn mở app **từ biểu tượng** trên màn hình chính.

## Cập nhật app

### Cách nhanh: nhờ Claude
Mở phiên Claude trong thư mục `D:\claude-anti\app tài chính`, nói tính năng cần sửa / thêm.
Claude sẽ sửa code, chạy thử, tăng `VERSION`, đưa lên GitHub và chép bản sao sang Google Drive.

### Tự làm
1. Sửa `index.html` (ví dụ bằng Antigravity).
2. Mở `sw.js`, tăng `VERSION` (ví dụ `sothuchi-v2` thành `sothuchi-v3`).
3. Mở PowerShell trong thư mục app và chạy:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -Message "Mô tả thay đổi"
   ```
   (Hoặc vào trang GitHub của repo → **Add file → Upload files**, kéo thả các file đã sửa, **Commit**.)
4. Chờ 1–2 phút để GitHub Pages đăng bản mới.

### Trên điện thoại sau khi cập nhật
1. Bật mạng, mở app. App tự tải bản mới.
2. Nếu chưa thấy thay đổi: **đóng hẳn app** (vuốt khỏi danh sách đa nhiệm) rồi mở lại.

## Chuyển dữ liệu giữa các thiết bị
1. Máy cũ: **Cài đặt → Sao lưu (JSON)**.
2. Gửi file `.json` sang máy mới (Zalo, email, Google Drive…).
3. Máy mới: **Cài đặt → Khôi phục**, chọn file vừa gửi.

## Lưu ý quan trọng
- **Không đổi địa chỉ app** (tên repo, tên tài khoản GitHub). Dữ liệu gắn với địa chỉ web: đổi địa chỉ thì app mới sẽ trống.
- Cập nhật app **không** làm mất dữ liệu. Gỡ app hoặc xóa dữ liệu trình duyệt thì **có thể mất**,
  nên hãy **Sao lưu (JSON)** định kỳ, nhất là trước khi gỡ hay đổi máy.
- Trên iPhone, dữ liệu của app đã cài (mở từ màn hình chính) tách riêng với dữ liệu khi mở bằng Safari.
