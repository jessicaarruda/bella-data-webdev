// Service Worker mínimo para instalabilidade do PWA (HU05).
// Sem CacheStorage: cache offline (PA18) está fora do MVP e dados clínicos não podem ser armazenados (ADR 0001 / LGPD).
self.addEventListener("install", () => self.skipWaiting());

self.addEventListener("activate", (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener("fetch", () => {});
