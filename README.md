# Tapet

Joc del Tapet fet amb Godot 4.8.

## Executar localment

Obre `project.godot` amb Godot i executa l’escena principal.

Per jugar en local, tria els jugadors humans i CPU des del menú **Jugar**.

## Multijugador en línia

El multijugador usa un servidor WebSocket Python autoritari. Hi ha una sala independent per
cada codi i es permeten entre 2 i 4 jugadors.

### Servidor local

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r server/requirements.txt
python server/server.py
```

El servidor escolta a `ws://localhost:8080`.

### Provar

```bash
cd server
python -m unittest -v
```

### Desplegar el servidor

El directori [`server/`](/mnt/e6bd685b-f931-4b61-8806-5cb11171222b/Github/VGS_CCG/vgs-ccg/server) conté un Dockerfile compatible amb Render, Railway, Fly.io i altres plataformes
de contenidors.

1. Puja el repositori a GitHub.
2. Crea un servei web Docker i fes-lo apuntar a l’arrel del projecte.
3. Render/Fly/Railway detectaran el Dockerfile.
4. Confirma que el servei públic és HTTPS i que WebSocket està habilitat.
5. Apunta la URL del client a `wss://domini-del-servidor`.

L’exemple [`render.yaml`](/mnt/e6bd685b-f931-4b61-8806-5cb11171222b/Github/VGS_CCG/vgs-ccg/render.yaml) configura Render perquè construeixi `server/Dockerfile`
i escolti el port que Render assigna automàticament.

### Configurar l’exportació web

Abans d’exportar:

1. Obre **Project > Project Settings > Multiplayer**.
2. Posiciona `websocket_url` a la URL pública `wss://domini-del-servidor`.
3. Exporta amb el preset Web existent.
4. Pengea el contingut exportat a Itch.io.

Itch.io serveix el joc sobre HTTPS, per això cal una URL `wss://`, mai `ws://`.

### Funcionament de la sala

1. Un jugador crea una sala i rep un codi de 6 caràcters.
2. Els altres jugadors introdueixen el codi i el seu nom.
3. L’amfitrió comença quan hi ha almenys dos jugadors.
4. Les tirades i les picades s’envien al servidor i l’estat es sincronitza a tots els clients.
