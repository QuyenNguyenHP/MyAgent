# Claude Code qua Telegram

Bot Telegram chạy bằng Claude Code trên máy này, dùng đăng nhập Claude sẵn có trên máy. Bot là ai, biết gì và dùng skill nào do thư mục `profile/` quyết định; bot chỉ đọc/ghi được file trong thư mục `store/`.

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
- Mọi lệnh đọc/ghi file đều qua bộ kiểm tra: ngoài việc chỉ-đọc `profile/knowledge/` và các skill được bật, mọi đường dẫn ra ngoài `store/` (kể cả `..`, đường dẫn tuyệt đối, junction/symlink, đường dẫn mạng) đều bị chặn. Bộ kiểm tra lỗi thì cũng chặn.
- Bot không đọc cấu hình cá nhân của bạn (`~/.claude`: CLAUDE.md, MCP, hook); chỉ chép các skill được liệt kê trong `skills.txt` vào `.skills/` (chỉ đọc).
- Skill cần chạy script/lệnh (ví dụ tạo PDF bằng Python) sẽ không chạy được vì không có Bash.
- Đừng để file bí mật trong `store/`: bot đọc và gửi được mọi thứ trong đó.

## Cài đặt
1. Trên Telegram, nhắn `@BotFather` → `/newbot` → lấy token.
2. Copy `.env.example` thành `.env`, điền `TELEGRAM_BOT_TOKEN` và `ALLOWED_USER_IDS` (ID của bạn, lấy từ `@userinfobot`).
3. Chạy `install-autostart.ps1` — bot chạy ngầm, tự bật khi đăng nhập Windows, tự khởi động lại khi lỗi.

## Cài trên Linux (systemd)
Cần Python 3.10+ (kèm `python3-venv`), và chạy bằng user thường, không dùng sudo:
1. Cài Claude Code CLI: `curl -fsSL https://claude.ai/install.sh | bash`, rồi chạy `claude` một lần để đăng nhập.
2. Copy thư mục này sang máy Linux (bỏ `.venv`), tạo `.env` như trên.
3. `bash install-linux.sh` — tạo venv, cài thư viện và service `claude-telegram` (tự chạy khi khởi động máy, tự chạy lại khi lỗi).
- Log: `journalctl -u claude-telegram -f` · Dừng/bật: `sudo systemctl stop|start claude-telegram`
- Gỡ: `sudo systemctl disable --now claude-telegram && sudo rm /etc/systemd/system/claude-telegram.service`

## Lệnh
- `/new` phiên mới · `/stop` dừng · `/status` trạng thái · `/reload` nạp lại skill
- Gửi ảnh/file kèm chú thích: file được lưu vào `store/uploads/`.
- Nhận file: cứ nhờ bot ("gửi tôi bảng giá", "tạo file ghi chú rồi gửi tôi"). Bot dùng công cụ `send_file`, chỉ gửi được file trong `store/`: ảnh tới 10 MB hiện dạng ảnh, file khác tới 50 MB (giới hạn của bot Telegram).

## Lưu ý
- Chỉ ID trong `ALLOWED_USER_IDS` dùng được bot — đừng lộ token bot.
- Máy phải bật, đã đăng nhập và không ngủ. Tắt ngủ khi cắm sạc: `powercfg /change standby-timeout-ac 0`
- Log: `bot.log`, `runner.log`. Gỡ: `Unregister-ScheduledTask -TaskName ClaudeTelegramBot -Confirm:$false`
