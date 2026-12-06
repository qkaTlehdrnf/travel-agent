/* 브라우저(PWA)용 오프라인 캐시. 온라인이면 항상 최신을 받고(네트워크 우선), 오프라인이면 마지막으로 받은 것을 쓴다.
   안드로이드 앱(WebView)은 이 파일을 쓰지 않는다(네이티브가 같은 역할). */
const C = 'travel-agent-web';
self.addEventListener('install', (e) => {
  self.skipWaiting();
  e.waitUntil(fetch('version.json', { cache: 'no-store' }).then((r) => r.json())
    .then((v) => caches.open(C).then((c) => c.addAll(['./', 'version.json', ...v.files]))).catch(() => { }));
});
self.addEventListener('activate', (e) => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', (e) => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin) return;
  e.respondWith(fetch(e.request).then((r) => {
    if (r.ok) { const cp = r.clone(); caches.open(C).then((c) => c.put(e.request, cp)); }
    return r;
  }).catch(() => caches.match(e.request, { ignoreSearch: true }).then((r) => r || caches.match('./'))));
});
