# n8n on Render

This repo packages your local `n8n` Docker setup for a Render web service so your frontend can call a public webhook URL instead of `localhost`.

## What changed

- `docker-compose.yml` now uses environment variables instead of hardcoded localhost-only values.
- `Dockerfile` and `start-n8n.sh` make `n8n` listen on Render's dynamic `PORT`.
- `render.yaml` defines a Render Docker web service with a persistent disk mounted at `/home/node/.n8n`.
- `.env.example` shows the local variables needed for Compose.

## Local usage

1. Copy `.env.example` to `.env`.
2. Set `N8N_ENCRYPTION_KEY` to the same key as your current local instance if you want to keep existing credentials working.
3. Run `docker compose up --build`.

## Render deployment

1. Push this folder to a Git repo connected to Render.
2. Create a new Render Blueprint or Web Service from the repo.
3. If you use the Blueprint, Render will read `render.yaml`.
4. Add a persistent disk mounted to `/home/node/.n8n` if Render does not create it automatically from the Blueprint.
5. Set these secret env vars in Render:
   - `N8N_BASIC_AUTH_USER`
   - `N8N_BASIC_AUTH_PASSWORD`
   - `N8N_ENCRYPTION_KEY`
6. Use your current local encryption key if you plan to migrate existing `n8n` credentials/workflows. Your current local key is stored in `n8n_data/config`, so do not commit that file to a public repo.
7. Deploy. Your production editor URL will be `https://<your-render-service>.onrender.com`.

## Required n8n production settings

Render should end up with these effective values:

- `N8N_PROTOCOL=https`
- `N8N_HOST=<your-render-service>.onrender.com`
- `N8N_EDITOR_BASE_URL=https://<your-render-service>.onrender.com`
- `WEBHOOK_URL=https://<your-render-service>.onrender.com/`

Those values are what make `n8n` generate public webhook URLs instead of `http://localhost:5678/...`.

## Frontend connection

Your deployed frontend is:

- `https://my-drive-application-1.onrender.com/drive`

After `n8n` is live on Render, update the frontend webhook target from localhost to:

```text
https://<your-render-service>.onrender.com/webhook/<your-webhook-path>
```

If your frontend sends a file with `FormData`, the request should look like this:

```js
const formData = new FormData();
formData.append("file", file);

await fetch("https://<your-render-service>.onrender.com/webhook/<your-webhook-path>", {
  method: "POST",
  body: formData,
});
```

The field name must stay `file` because your workflow logs show the Google Drive node expects binary data on the `file` property.

## Important note about this repo

This folder contains local runtime data in `n8n_data/`, including SQLite files and logs. That data is intentionally excluded from the Docker build with `.dockerignore` because Render should use its own persistent disk for runtime state.
