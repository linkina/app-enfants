{{flutter_js}}
{{flutter_build_config}}

// L'app s'affiche dans #app, en plein écran, sans service worker.
// Le numéro de version force le navigateur à charger le nouveau code après une mise à jour.
const fanousVersion = '2026122907';
for (const b of (_flutter.buildConfig?.builds ?? [])) {
  b.mainJsPath = 'main.dart.js?v=' + fanousVersion;
}
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const host = document.querySelector('#app');
    const appRunner = await engineInitializer.initializeEngine({ hostElement: host });
    await appRunner.runApp();
    window.fanoosiReady?.();
  },
});
