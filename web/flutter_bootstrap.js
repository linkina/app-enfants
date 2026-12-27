{{flutter_js}}
{{flutter_build_config}}

// L'app s'affiche dans #app (cadre de téléphone sur grand écran), sans service worker.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const host = document.querySelector('#app');
    const appRunner = await engineInitializer.initializeEngine({ hostElement: host });
    document.querySelector('#loading')?.remove();
    await appRunner.runApp();
  },
});
