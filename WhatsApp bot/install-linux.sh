#!/usr/bin/env bash
# Install the WhatsApp bot as a systemd service on Linux: starts at boot, restarts on crash.
# Run as your normal user (the one logged in to Claude); it uses sudo only for systemd.
# Remove: sudo systemctl disable --now claude-whatsapp && sudo rm /etc/systemd/system/claude-whatsapp.service
set -euo pipefail

SERVICE=claude-whatsapp
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

if [ "$(id -u)" -eq 0 ]; then
  echo "Chạy script bằng user thường (user đã đăng nhập Claude), không dùng sudo. Script tự gọi sudo khi cần." >&2
  exit 1
fi

# --- Node.js >= 20
NODE="$(command -v node || true)"
[ -n "$NODE" ] || { echo "Thiếu Node.js 20+. Xem https://nodejs.org hoặc dùng nvm." >&2; exit 1; }
"$NODE" -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 20 ? 0 : 1)' \
  || { echo "Cần Node.js 20 trở lên (đang có $("$NODE" -v))." >&2; exit 1; }

# --- .env
[ -f .env ] || { cp .env.example .env; echo "Đã tạo .env từ mẫu (mặc định: ra lệnh trong khung chat với chính mình)."; }

# --- Claude Code CLI + login
CLAUDE="$(command -v claude || true)"
[ -n "$CLAUDE" ] || [ ! -x "$HOME/.local/bin/claude" ] || CLAUDE="$HOME/.local/bin/claude"
if [ -z "$CLAUDE" ]; then
  echo "Chưa có Claude Code CLI. Cài:  curl -fsSL https://claude.ai/install.sh | bash" >&2
  echo "rồi chạy 'claude' một lần để đăng nhập, sau đó chạy lại script này." >&2
  exit 1
fi
if [ ! -f "$HOME/.claude/.credentials.json" ] && ! grep -Eq '^ANTHROPIC_API_KEY=.+' .env; then
  echo "Cảnh báo: chưa thấy đăng nhập Claude. Chạy 'claude' một lần để đăng nhập (hoặc thêm ANTHROPIC_API_KEY vào .env)." >&2
fi

# --- packages (node_modules copied from Windows won't work here: reinstall)
if [ ! -f node_modules/.linux-installed ]; then
  rm -rf node_modules
  npm install --omit=dev --no-audit --no-fund
  touch node_modules/.linux-installed
fi

# --- WhatsApp link (needs an interactive QR scan once)
if [ ! -f auth/creds.json ] || ! grep -q '"registered": *true\|"me":' auth/creds.json; then
  echo
  echo "Chưa liên kết WhatsApp. Chạy:  cd \"$DIR\" && node bot.mjs"
  echo "Quét mã QR (WhatsApp > Thiết bị đã liên kết > Liên kết thiết bị), đợi dòng 'Connected', bấm Ctrl+C,"
  echo "rồi chạy lại script này."
  exit 1
fi

# --- systemd unit
UNIT="/etc/systemd/system/$SERVICE.service"
sudo tee "$UNIT" >/dev/null <<EOF
[Unit]
Description=Claude Code WhatsApp bot
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$(id -un)
WorkingDirectory=$DIR
ExecStart="$NODE" "$DIR/bot.mjs"
Environment=PATH=$(dirname "$NODE"):$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
Environment=CLAUDE_CLI_PATH=$CLAUDE
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now "$SERVICE"
sleep 3
systemctl --no-pager --lines=5 status "$SERVICE" || true
echo
echo "Xong. Log: journalctl -u $SERVICE -f   (hoặc $DIR/bot.log)"
