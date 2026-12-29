{{flutter_js}}
{{flutter_build_config}}

// L'app s'affiche dans #app (cadre de téléphone sur grand écran), sans service worker.
// Le numéro de version force le navigateur à charger le nouveau code après une mise à jour.
const fanousVersion = '2026122809';
for (const b of (_flutter.buildConfig?.builds ?? [])) {
  b.mainJsPath = 'main.dart.js?v=' + fanousVersion;
}
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const host = document.querySelector('#app');
    const appRunner = await engineInitializer.initializeEngine({ hostElement: host });
    document.querySelector('#loading')?.remove();
    await appRunner.runApp();
  },
});
