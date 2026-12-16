#!/usr/bin/env bash
# Install the Telegram bot as a systemd service on Linux: starts at boot, restarts on crash.
# Run as your normal user (the one logged in to Claude); it uses sudo only for systemd.
# Remove: sudo systemctl disable --now claude-telegram && sudo rm /etc/systemd/system/claude-telegram.service
set -euo pipefail

SERVICE=claude-telegram
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

if [ "$(id -u)" -eq 0 ]; then
  echo "Chạy script bằng user thường (user đã đăng nhập Claude), không dùng sudo. Script tự gọi sudo khi cần." >&2
  exit 1
fi

# --- Python
PY="$(command -v python3 || true)"
[ -n "$PY" ] || { echo "Thiếu python3. Ví dụ: sudo apt install python3 python3-venv" >&2; exit 1; }
"$PY" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' \
  || { echo "Cần Python 3.10 trở lên." >&2; exit 1; }

# --- .env
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Đã tạo .env. Điền TELEGRAM_BOT_TOKEN và ALLOWED_USER_IDS rồi chạy lại script này."
  exit 1
fi
grep -Eq '^TELEGRAM_BOT_TOKEN=.+' .env || { echo "Chưa điền TELEGRAM_BOT_TOKEN trong .env" >&2; exit 1; }
grep -Eq '^ALLOWED_USER_IDS=.+' .env || { echo "Chưa điền ALLOWED_USER_IDS trong .env" >&2; exit 1; }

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

# --- venv + packages
[ -x .venv/bin/python ] || "$PY" -m venv .venv
.venv/bin/python -m pip install -q --upgrade pip
.venv/bin/python -m pip install -q -r requirements.txt

# --- systemd unit
UNIT="/etc/systemd/system/$SERVICE.service"
sudo tee "$UNIT" >/dev/null <<EOF
[Unit]
Description=Claude Code Telegram bot
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$(id -un)
WorkingDirectory=$DIR
ExecStart="$DIR/.venv/bin/python" "$DIR/bot.py"
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
Environment=CLAUDE_CLI_PATH=$CLAUDE
Environment=PYTHONUNBUFFERED=1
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
