#!/bin/bash
set -euo pipefail
now() { date +%s.%N; }
lap() { awk -v a="$1" -v b="$(now)" 'BEGIN{printf "%.1f", b-a}'; }
say() { echo "BENCH $1=$2"; }
say nproc "$(nproc)"
say mem_mb "$(free -m | awk '/Mem:/{print $2}')"
say cpu "\"$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo)\""
command -v cargo >/dev/null || { [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"; }
say rustc "\"$(rustc --version)\""
work=$(mktemp -d)
cd "$work"
t=$(now); git clone -q --depth 1 --branch 14.1.1 https://github.com/BurntSushi/ripgrep rg; say clone_s "$(lap "$t")"
cd rg
t=$(now); cargo fetch --locked -q; say cargo_fetch_s "$(lap "$t")"
t=$(now); cargo build --release --locked -q; say rg_release_build_s "$(lap "$t")"
t=$(now); rc=0; cargo test --locked -q --workspace > "$work/test.log" 2>&1 || rc=$?; say rg_test_build_and_run_s "$(lap "$t")"; say rg_test_rc "$rc"
[ "$rc" = 0 ] || grep -E 'FAILED|panicked|failures:' "$work/test.log" | head -10
cd "$work"
mkdir img && cd img
cat > Dockerfile <<'EOF'
FROM node:22-bookworm-slim
WORKDIR /app
RUN printf '{"name":"b","version":"1.0.0","dependencies":{"typescript":"5.6.3","esbuild":"0.24.0","express":"4.21.1","lodash":"4.17.21","next":"15.0.3","react":"18.3.1","react-dom":"18.3.1"}}' > package.json && npm install --no-audit --no-fund --loglevel=error
COPY app.ts .
RUN npx tsc --target es2022 app.ts && node app.js
EOF
echo 'const n: number = 1; console.log(n);' > app.ts
export DOCKER_BUILDKIT=1
t=$(now); docker build -q -t bench:1 . >/dev/null; say docker_build_cold_s "$(lap "$t")"
echo 'const n: number = 2; console.log(n);' > app.ts
t=$(now); docker build -q -t bench:2 . >/dev/null; say docker_build_cached_s "$(lap "$t")"
say done 1
