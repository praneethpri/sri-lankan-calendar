# Sri Lankan Calendar

[Download the Linux x86-64 AppImage](https://github.com/praneethpri/sri-lankan-calendar/releases/latest/download/Sri-Lankan-Calendar.AppImage)

Make the download executable and launch it. Run `./install.sh` from this checkout with the AppImage beside it to add a desktop launcher.

Hover over a red-bordered date or focus it with Tab for holiday details. Dates follow Colombo time. The calendar loads [Nivadu](https://nivadu.sandaru.one/developers/) and saves successful responses. Offline data covers [2026](https://www.cbsl.gov.lk/en/node/19362) and [2027](https://www.cbsl.gov.lk/en/about/about-the-bank/bank-holidays-2027) from the Central Bank of Sri Lanka. All weekends are bank holidays. Later years depend on published API data.

## Build

Install Elm 0.19.2, Node.js, Rust and the Tauri 2 Linux prerequisites including WebKitGTK 4.1. Run `./build.sh`. With Playwright and Chromium installed, run `NODE_PATH=$(npm root -g) node test.cjs` for the UI checks and screenshot.
![Calendar window](calendar.png)
