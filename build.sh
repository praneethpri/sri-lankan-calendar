#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
elm make src/Main.elm --optimize --output=dist/elm.js
npx --yes @tauri-apps/cli@2.12.6 build --bundles appimage
cp src-tauri/target/release/bundle/appimage/*_amd64.AppImage Sri-Lankan-Calendar.AppImage
