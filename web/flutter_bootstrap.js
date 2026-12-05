{{flutter_js}}
{{flutter_build_config}}

(async () => {
  const serviceWorkerVersion = {{flutter_service_worker_version}};
  if (serviceWorkerVersion !== null && "serviceWorker" in navigator) {
    const registration = (async () => {
      await navigator.serviceWorker.register(
        "service_worker.js?v=" + serviceWorkerVersion,
      );
      await navigator.serviceWorker.ready;
      if (!navigator.serviceWorker.controller) {
        await new Promise((resolve) => {
          const timer = setTimeout(resolve, 3000);
          navigator.serviceWorker.addEventListener(
            "controllerchange",
            () => {
              clearTimeout(timer);
              resolve();
            },
            { once: true },
          );
        });
      }
    })();
    await Promise.race([
      registration.catch((error) => {
        console.warn("Service worker registration failed", error);
      }),
      new Promise((resolve) => setTimeout(resolve, 4000)),
    ]);
  }
  _flutter.loader.load();
})();
