{{flutter_js}}
{{flutter_build_config}}

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('offline_worker.js').catch((error) => {
    console.warn('Smart Campus could not prepare offline startup.', error);
  });
}

_flutter.loader.load({ config: { canvasKitVariant: 'full' } });
