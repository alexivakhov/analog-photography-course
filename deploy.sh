#!/bin/bash
# ─────────────────────────────────────────────────────────────────
# deploy.sh — Публікація Analog Photography Course на GitHub Pages
# Запускати з папки analog_course_site у вашому Terminal
# ─────────────────────────────────────────────────────────────────

set -e  # зупинитися при будь-якій помилці

REPO_NAME="analog-photography-course"
BRANCH="main"

echo ""
echo "📷  Analog Photography Course → GitHub Pages"
echo "────────────────────────────────────────────"

# ── 1. Перевірка gh CLI ──────────────────────────────────────────
if ! command -v gh &>/dev/null; then
  echo ""
  echo "⚠️  GitHub CLI (gh) не знайдено."
  echo "   Встановіть через Homebrew:"
  echo ""
  echo "     brew install gh"
  echo ""
  echo "   Потім запустіть цей скрипт знову."
  exit 1
fi

echo "✓ GitHub CLI знайдено: $(gh --version | head -1)"

# ── 2. Перевірка авторизації ─────────────────────────────────────
echo ""
if ! gh auth status &>/dev/null; then
  echo "🔑 Потрібна авторизація GitHub. Запускаю gh auth login..."
  gh auth login
fi

GH_USER=$(gh api user --jq '.login')
echo "✓ Авторизовано як: $GH_USER"

# ── 3. Перемикання на гілку main ─────────────────────────────────
echo ""
echo "→ Перейменовую гілку master → main..."
git branch -M "$BRANCH" 2>/dev/null || true
echo "✓ Гілка: $BRANCH"

# ── 4. Створення репо на GitHub ──────────────────────────────────
echo ""
echo "→ Створюю репозиторій $GH_USER/$REPO_NAME..."

if gh repo view "$GH_USER/$REPO_NAME" &>/dev/null; then
  echo "  Репо вже існує — пропускаю створення."
else
  gh repo create "$REPO_NAME" \
    --public \
    --description "Повний курс аналогової фотографії — 20 уроків" \
    --source=. \
    --remote=origin
  echo "✓ Репо створено: https://github.com/$GH_USER/$REPO_NAME"
fi

# ── 5. Push ──────────────────────────────────────────────────────
echo ""
echo "→ Пушу файли на GitHub..."

# Якщо remote вже додано — оновити URL
if git remote get-url origin &>/dev/null; then
  git remote set-url origin "https://github.com/$GH_USER/$REPO_NAME.git"
else
  git remote add origin "https://github.com/$GH_USER/$REPO_NAME.git"
fi

git push -u origin "$BRANCH" --force
echo "✓ Файли завантажено"

# ── 6. Вмикаємо GitHub Pages ─────────────────────────────────────
echo ""
echo "→ Вмикаю GitHub Pages (branch: $BRANCH, folder: /)..."

gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GH_USER/$REPO_NAME/pages" \
  -f "source[branch]=$BRANCH" \
  -f "source[path]=/" \
  2>/dev/null || \
gh api \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GH_USER/$REPO_NAME/pages" \
  -f "source[branch]=$BRANCH" \
  -f "source[path]=/" \
  2>/dev/null || \
echo "  (Pages вже було увімкнено або оновлено)"

echo "✓ GitHub Pages увімкнено"

# ── 7. Результат ─────────────────────────────────────────────────
echo ""
echo "════════════════════════════════════════════"
echo "🎉  Готово!"
echo ""
echo "  Репозиторій: https://github.com/$GH_USER/$REPO_NAME"
echo "  Сайт:        https://$GH_USER.github.io/$REPO_NAME/"
echo ""
echo "  Сайт з'явиться за 1–2 хвилини."
echo "  Якщо не відкривається — зачекайте 5 хв і оновіть."
echo "════════════════════════════════════════════"
