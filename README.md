# AI Connect — Flutter WebView Example

A minimal Flutter app that loads an [AI Connect](https://github.com/tensorpass/aiconnect)
chat page inside a WebView. AI Connect currently ships packages for React,
Web Components, MCP and AI SDKs — there is no Flutter/Dart package yet, so
embedding it in a Flutter app today means hosting the chat page in a WebView.

## Run it

```bash
flutter pub get
flutter run --dart-define=AICONNECT_URL=https://your-page.example/chat
```

Replace the URL with a page that has AI Connect installed. Without the
define, the app loads `https://example.com` as a placeholder.

## What the example handles

- JavaScript enabled (`JavaScriptMode.unrestricted`) — the chat needs it.
- A loading progress bar while the page loads.
- Main-frame load errors shown in-app instead of a blank screen;
  subresource errors are ignored so they cannot blank the chat.
- A reload action in the app bar.

## Platform notes for sign-in inside the WebView

Web sign-in inside an embedded WebView is the known hard part here, and it
behaves differently per platform (see AI Connect issues #1134/#1135 for
Android `webview_flutter` sign-in, and #1487 / PR #1604 for iOS):

- **Android (Chromium WebView):** cookies persist in the WebView's own
  store, separate from Chrome. Sign-in usually works if third-party cookies
  are accepted for the chat origin; test the full sign-in round trip, not
  just the first page load.
- **iOS (WKWebView):** cookie and storage behaviour is stricter, and some
  identity providers refuse to complete sign-in inside an embedded WebView.
  Where that happens, the reliable pattern is to run sign-in in
  `ASWebAuthenticationSession` (system browser) and hand the resulting
  session back to the WebView, rather than fighting WKWebView restrictions.

This example deliberately does not claim either flow is verified on a real
device — it is a starting point for testing your own AI Connect page on
Android and iOS hardware.

## Why this exists

Built by Muhammad Adnan Ashraf (Flutter developer) while exploring how
AI Connect could be embedded in Flutter apps.
