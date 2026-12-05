const version = new URL(self.location.href).searchParams.get("v") || "dev";
const cacheName = "openaire-shell-" + version;
const scopeUrl = new URL(self.registration.scope);
const appRoot = scopeUrl.href;
const scopePath = scopeUrl.pathname.endsWith("/")
  ? scopeUrl.pathname
  : scopeUrl.pathname + "/";
const canonicalIndex = new URL("index.html", appRoot).href;
const navigationPaths = new Set([scopePath, scopePath + "index.html"]);
const staticFiles = [
  "index.html",
  "flutter_bootstrap.js",
  "main.dart.js",
  "manifest.json",
  "favicon.png",
  "canvaskit/chromium/canvaskit.js",
  "canvaskit/chromium/canvaskit.wasm",
  "assets/AssetManifest.bin",
  "assets/AssetManifest.bin.json",
  "assets/FontManifest.json",
  "assets/fonts/MaterialIcons-Regular.otf",
  "assets/assets/fonts/Roboto-Regular.ttf",
  "assets/assets/fonts/Roboto-Medium.ttf",
  "assets/assets/fonts/Roboto-Bold.ttf",
  "assets/packages/cupertino_icons/assets/CupertinoIcons.ttf",
  "assets/shaders/ink_sparkle.frag",
  "assets/shaders/stretch_effect.frag",
  "assets/packages/material_ui/shaders/ink_sparkle.frag",
];
const staticUrls = staticFiles.map((path) => new URL(path, appRoot).href);
const staticByPath = new Map(
  staticUrls.map((url) => [new URL(url).pathname, url]),
);
const staticPaths = new Set(staticByPath.keys());

self.addEventListener("install", (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(cacheName);
      await cache.addAll(
        [appRoot, ...staticUrls].map(
          (url) => new Request(url, { cache: "reload" }),
        ),
      );
      await self.skipWaiting();
    })(),
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys().catch(() => []);
      await Promise.allSettled(
        keys
          .filter((key) => key.startsWith("openaire-shell-") && key !== cacheName)
          .map((key) => caches.delete(key)),
      );
      await self.clients.claim();
    })(),
  );
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  if (request.method !== "GET") return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  if (request.mode === "navigate") {
    if (!navigationPaths.has(url.pathname)) return;
    event.respondWith(networkFirstNavigation(request));
    return;
  }
  if (!staticPaths.has(url.pathname)) return;
  event.respondWith(networkFirstAsset(request));
});

async function networkFirstNavigation(request) {
  try {
    return await fetch(request);
  } catch (error) {
    const cached = await matchCache(canonicalIndex);
    if (cached) return cached;
    throw error;
  }
}

async function networkFirstAsset(request) {
  try {
    return await fetch(request);
  } catch (error) {
    const url = new URL(request.url);
    const canonical = staticByPath.get(url.pathname) || request;
    const cached = await matchCache(canonical);
    if (cached) return cached;
    throw error;
  }
}

async function matchCache(key) {
  try {
    const cache = await caches.open(cacheName);
    return await cache.match(key);
  } catch (error) {
    return undefined;
  }
}
