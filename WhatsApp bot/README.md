# Claude Code qua WhatsApp

Bot WhatsApp chạy bằng Claude Code trên máy này, dùng đăng nhập Claude sẵn có. Bot đăng nhập như một **thiết bị liên kết** của tài khoản WhatsApp của bạn (giống WhatsApp Web), không cần tài khoản doanh nghiệp hay máy chủ công khai. Bot là ai, biết gì và dùng skill nào do thư mục `profile/` quyết định; bot chỉ đọc/ghi được file trong thư mục `store/`.

## Thư mục
| | |
|---|---|
| `profile/persona.md` | Tên, tính cách, cách xưng hô, giọng điệu, quy tắc trả lời |
| `profile/knowledge/` | File `.md`/`.txt`/`.csv`/`.pdf` bot cần biết (bảng giá, FAQ, hướng dẫn...). Nhỏ (< ~60.000 ký tự): đưa hết vào prompt; lớn hơn hoặc có PDF: bot tra cứu theo mục lục (tìm và đọc đúng đoạn). File trong `knowledge/core/` luôn được đưa vào prompt. Bot chỉ đọc, không sửa và không gửi được các file này. Xem `knowledge/README.md` |
| `profile/skills.txt` | Tên các skill bot được dùng, mỗi dòng một tên (lấy từ `profile/skills/` hoặc `~/.claude/skills/`) |
| `store/` | **Nơi duy nhất bot đọc/ghi và gửi file.** File người dùng gửi nằm ở `store/uploads/` |

Sửa persona và kiến thức là có hiệu lực ngay ở tin nhắn tiếp theo; sửa `skills.txt` thì gõ `/reload`. `/status` cho biết kiến thức đang ở chế độ nào.

## Bảo mật
- Bot chỉ có công cụ đọc/ghi/tìm file (bị khoá trong `store/`), dùng skill, gửi file từ `store/`, và tìm kiếm web (`WEB_TOOLS`). **Không** có Bash/PowerShell, không tạo agent con, không dùng MCP/connector của bạn.
- Mọi lệnh đọc/ghi file đều qua bộ kiểm tra: ngoài việc chỉ-đọc `profile/knowledge/` và các skill được bật, mọi đường dẫn ra ngoài `store/` (kể cả `..`, đường dẫn tuyệt đối, junction/symlink, đường dẫn mạng) đều bị chặn. Bộ kiểm tra lỗi thì cũng chặn. Mã nguồn, `.env` và `auth/` vì vậy không đọc hay gửi được.
- Bot không đọc cấu hình cá nhân của bạn (`~/.claude`: CLAUDE.md, MCP, hook); chỉ chép các skill được liệt kê trong `skills.txt` vào `.skills/` (chỉ đọc).
- Skill cần chạy script/lệnh (ví dụ tạo PDF bằng Python) sẽ không chạy được vì không có Bash.
- Đừng để file bí mật trong `store/`: bot đọc và gửi được mọi thứ trong đó.

## Cài đặt
1. Copy `.env.example` thành `.env` (mặc định đã dùng được: ra lệnh trong khung chat "Nhắn tin cho chính mình").
2. Liên kết WhatsApp lần đầu: mở PowerShell trong thư mục này, chạy `node bot.mjs`, rồi trên điện thoại vào WhatsApp → Thiết bị đã liên kết → Liên kết thiết bị và quét mã QR (hiện trong cửa sổ, đồng thời lưu ở `qr.png`). Khi log báo `Connected`, bấm Ctrl+C.
3. Chạy `install-autostart.ps1` để bot chạy ngầm 24/7, tự bật khi đăng nhập Windows và tự khởi động lại khi lỗi.

## Cài trên Linux (systemd)
Cần Node.js 20+, và chạy bằng user thường, không dùng sudo:
1. Cài Claude Code CLI: `curl -fsSL https://claude.ai/install.sh | bash`, rồi chạy `claude` một lần để đăng nhập.
2. Copy thư mục này sang máy Linux (không cần `node_modules`; script tự cài lại cho Linux).
3. Liên kết WhatsApp: `npm install` rồi `node bot.mjs`, quét QR, thấy `Connected` thì Ctrl+C. (Có thể copy thư mục `auth/` từ máy cũ, nhưng đừng để hai máy chạy cùng lúc.)
4. `bash install-linux.sh` — cài service `claude-whatsapp` (tự chạy khi khởi động máy, tự chạy lại khi lỗi).
- Log: `journalctl -u claude-whatsapp -f` · Dừng/bật: `sudo systemctl stop|start claude-whatsapp`
- Gỡ: `sudo systemctl disable --now claude-whatsapp && sudo rm /etc/systemd/system/claude-whatsapp.service`

## Sử dụng
- Mở khung chat với chính bạn trên WhatsApp và nhắn yêu cầu. Muốn cho số khác dùng thì thêm vào `ALLOWED_NUMBERS`.
- `/new` phiên mới · `/stop` dừng · `/status` trạng thái · `/reload` nạp lại skill
- Gửi ảnh/file/ghi âm kèm chú thích: file được lưu vào `store/uploads/`.
- Nhận file: cứ nhờ bot ("gửi tôi bảng giá", "tạo file ghi chú rồi gửi tôi"). Bot dùng công cụ `send_file`, chỉ gửi được file trong `store/`: ảnh và video MP4 tới 16 MB hiện trực tiếp, file khác tới 100 MB gửi dạng tài liệu.

## Lưu ý
- Thư viện Baileys là WhatsApp Web **không chính thức**: WhatsApp có thể khoá số dùng bot. Nên dùng số phụ nếu lo ngại.
- Thư mục `auth/` chứa phiên đăng nhập WhatsApp, đừng chia sẻ. Xoá nó (hoặc gỡ thiết bị trên điện thoại) để đăng xuất.
- Chỉ khung chat với chính bạn và các số trong `ALLOWED_NUMBERS` được dùng bot.
- Máy phải bật, đã đăng nhập, không ngủ: `powercfg /change standby-timeout-ac 0`. Điện thoại không cần bật liên tục.
- Log: `bot.log`, `runner.log`. Gỡ: `Unregister-ScheduledTask -TaskName ClaudeWhatsAppBot -Confirm:$false`
