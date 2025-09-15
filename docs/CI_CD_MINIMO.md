### CI/CD mínimo — Heroku (Docker) + Vercel

Guarda esto como `.github/workflows/deploy.yml` en cada repo a automatizar.

```yaml
name: Deploy
on:
  push:
    branches: [ "main" ]
jobs:
  heroku:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build & Push to Heroku
        run: |
          echo "${{ secrets.HEROKU_API_KEY }}" | docker login --username=_ --password-stdin registry.heroku.com
          docker build -t app .
          docker tag app registry.heroku.com/${{ secrets.HEROKU_APP }}/web
          docker push registry.heroku.com/${{ secrets.HEROKU_APP }}/web
      - name: Release
        run: heroku container:release web --app ${{ secrets.HEROKU_APP }}
  vercel:
    runs-on: ubuntu-latest
    needs: heroku
    steps:
      - uses: actions/checkout@v4
      - run: npx vercel deploy --token ${{ secrets.VERCEL_TOKEN }} --prod
```

Secrets necesarios (GitHub → Settings → Secrets and variables → Actions):
- `HEROKU_API_KEY`
- `HEROKU_APP` (ej. `panacea-icono`)
- `VERCEL_TOKEN`

Recomendaciones:
- Mantener `.env.example` sin secretos y usar GitHub Secrets/Heroku Config Vars.
- Agregar job de `npm ci && npm test` cuando existan tests.
- Añadir health checks post-deploy (curl a `/health`).

