#!/bin/bash
# Perintah paksa (forced command) untuk kunci SSH GitHub Actions di authorized_keys:
#   restrict,command="/opt/cemtrack-docker/ci/ci-gate.sh" ssh-ed25519 AAAA... github-actions-cemtrack
# Kunci itu TIDAK bisa membuka shell: hanya empat aksi di bawah yang diizinkan, dan skrip yang
# dijalankan root-owned (tidak bisa diubah lewat CI). Pasang sekali, manual, lihat deploy/docker/CICD.md.
set -u
case "${SSH_ORIGINAL_COMMAND:-}" in
  load-image)       gunzip | sudo docker load ;;
  tag-previous)     for i in app ai; do sudo docker tag "cemtrack-$i:prod" "cemtrack-$i:previous" 2>/dev/null || true; done ;;
  release-backend)  sudo /opt/cemtrack-docker/ci/release-backend.sh ;;
  apply-frontend)   sudo /opt/cemtrack-docker/ci/deploy-frontend-apply.sh ;;
  *) echo "perintah ditolak" >&2; exit 126 ;;
esac
