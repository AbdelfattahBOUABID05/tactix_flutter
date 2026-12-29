#!/usr/bin/env bash
set -euo pipefail

git clone --depth 1 --branch stable https://github.com/flutter/flutter.git /tmp/tactix-flutter
export PATH="/tmp/tactix-flutter/bin:$PATH"

flutter pub get
flutter build web --release \
  --dart-define=SUPABASE_URL="${SUPABASE_URL:-}" \
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}"
