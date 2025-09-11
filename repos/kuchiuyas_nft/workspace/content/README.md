Kuchiuyas Content Registry

Propósito
- Registrar personajes, arcos narrativos, assets (texto/imagen/audio/video) y generar manifiestos NFT por arco.
- Mantener separación SFW/NSFW. Los bots solo publican SFW.

Estructura
- `lore/characters.json`: personajes (>=18 años) y atributos de rol/estilo.
- `lore/arcs.json`: arcos de la saga; contiene lista de `assets` por id.
- `assets/index.json`: catálogo de assets con `type`, `rating`, `path` y `hash` opcional.
- `nft/collections/<arc-id>/manifest.json`: manifest generado para minteo.
- `schemas/*.schema.json`: referencias de validación.

CLI
- Ruta: `workspace/scripts/content_registry.js`
- Uso:
  - `node workspace/scripts/content_registry.js init`
  - `node workspace/scripts/content_registry.js add-character --id alina --name "Alina" --species kuchiuyas --age 21`
  - `node workspace/scripts/content_registry.js add-arc --id arc1 --title "El despertar" --order 1`
  - `node workspace/scripts/content_registry.js add-asset --id img001 --type image --rating SFW --path /ipfs/Qm.../cover.png`
  - `node workspace/scripts/content_registry.js link-asset --arc arc1 --asset img001`
  - `node workspace/scripts/content_registry.js build-manifest --arc arc1 --chain algorand --royalties 500`
  - `node workspace/scripts/content_registry.js list assets`
  - `node workspace/scripts/content_registry.js bot-safe`

Notas
- `path` de assets puede ser IPFS/S3/URL o ruta relativa local (no se suben archivos pesados al repo).
- Mantén hashes (SHA256/Blake3) para trazabilidad.
- NSFW: quedará marcado en `rating` y se excluye del uso directo por bots.

