# LIGHTBORN Web Build and Hosting

LIGHTBORN now has a Godot Web export preset and a GitHub Actions workflow that exports the GDScript project to HTML5 and deploys the build to GitHub Pages after pushes to `main`. This is a browser-hosted single-player game; it does not add a game server or multiplayer backend.

## Browser export choices

- Godot 4.8 Compatibility renderer (WebGL 2) for the browser build.
- Single-threaded WebAssembly export, so it does not depend on cross-origin isolation response headers.
- Browser canvas resizes to the page and focuses on start.
- `user://` save data stays in that browser's IndexedDB-backed storage and is not synced with desktop saves or other browsers. Browser storage/cookies must be allowed for persistence; private browsing may discard saves.
- Keyboard and mouse controls are supported; touch controls are not included.

Godot's web exporter requires a browser with WebAssembly and WebGL 2 support. GitHub Pages serves static files over HTTPS and supports single-threaded Godot web builds. The workflow uses the Godot 4.8 export templates in CI; they are not bundled in this repository. See the official [Godot web export guide](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html) and [GitHub Pages custom workflow guide](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

## GitHub Pages setup

In the repository, open **Settings → Pages** and select **GitHub Actions** as the publishing source. The workflow will then build and publish on every push to `main` (or by manual run under **Actions → Build and deploy web game**).

For this repository, the expected site URL is:

`https://navaloknaik18.github.io/prime-spark/`

The first deployment can take a few minutes. Open the Actions run and confirm both `build` and `deploy` succeed before sharing the site URL. Changes to Godot project files trigger a fresh build.

## Local export

Install the Godot 4.8 export templates matching the editor version, then run:

```sh
godot --headless --editor --path . --import --quit
mkdir -p web-build
godot --headless --path . --export-release "Web" web-build/index.html
```

Serve `web-build/` from a local HTTP server to test it; opening the HTML file directly with `file://` does not provide the browser APIs Godot needs. For browser errors, inspect the developer console. See the [Godot Web export guide](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html).

## Render Gunicorn web service

This repository includes a Docker-based Render web service. The Docker build downloads the matching Godot 4.8 Linux editor and web export templates, imports the project, exports it to `web-build/`, then runs Flask under Gunicorn to serve the static export. Gunicorn is only the HTTP file server; it does not run Godot or add multiplayer/backend features.

1. In Render, choose **New → Blueprint** and connect `navaloknaik18/prime-spark`.
2. Select the repository's `render.yaml` and apply the Blueprint. It creates a free Docker web service named `prime-spark`.
3. Wait for the first Docker build to finish, then open the service's `onrender.com` URL. Render checks `/healthz` after startup.

The same service can be created manually as a Docker Web Service using the repository root as its context and `Dockerfile` as its Dockerfile path. The container starts Gunicorn with `app:app` and binds to Render's `$PORT`.

Render's free web services can spin down after inactivity and take about a minute to wake. Game saves remain in each player's browser storage; they are not stored by this server. See [Render Docker deployments](https://render.com/docs/docker), [Blueprint specification](https://render.com/docs/blueprint-spec), and [free service limits](https://render.com/docs/free).

## Limits

This is a static web deployment. It does not provide accounts, cloud saves, matchmaking, multiplayer, analytics, or a remote economy service. A future online service would require separate design, privacy/security decisions, and backend hosting. The browser build also needs visual/performance testing on target browsers before being described as broadly supported.
