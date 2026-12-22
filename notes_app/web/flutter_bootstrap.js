{{flutter_js}}
{{flutter_build_config}}

const loading = document.getElementById('loading');
const status = loading.querySelector('p');

_flutter.loader
  .load({
    onEntrypointLoaded: async (engine) => {
      status.textContent = 'Almost ready…';
      const app = await engine.initializeEngine();
      loading.remove();
      await app.runApp();
    },
  })
  .catch((error) => {
    console.error(error);
    status.textContent = 'Memento could not start. Reload the page to try again.';
  });
