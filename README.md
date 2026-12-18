# pkgbuilds

Recetas de paquete de Arch (PKGBUILD) de mis programas, para instalarlos con pacman y
meterlos en mi distro con [isobuilder](https://github.com/zebus3d/isobuilder).

> **No borres esta carpeta.** De aquí salen los programas propios de la ISO de ThunderOS:
> isobuilder la tiene elegida en «Programas» y compila estas recetas al crear la ISO. Si la
> borras de `~/github`, se recupera con `git clone git@github.com:zebus3d/pkgbuilds.git`.

| Paquete | Qué es |
|---|---|
| `forja` | Desarrollo de addons de Blender con Claude Code |
| `python-claude-agent-sdk` | Librería de Forja (no está en los repos de Arch) |
| `butaca` | Series y películas, con reproductor y envío a la tele |
| `atalaya` | Auditoría de seguridad: procesos, red y autoarranque |
| `myprinter` | Imprimir fotos a medida |
| `myprinter-ia` | Opcional: ampliar fotos con IA (~26 MB) |
| `wpsradar` | Auditoría WPS de tus propias redes Wi-Fi |
| `dolphin-video-tools` | Menús de clic derecho de Dolphin para vídeo, y el visor seqview |
| `flextile` | Script de KWin de mosaico automático (activar con `flextile-setup install`) |
| `mmd-viewer` | Visor de Markdown como la vista previa de VS Code |

Cada receta coge el código de la rama `main` de GitHub (lo último que se haya subido), no
de las carpetas locales.

## Instalar uno

```bash
cd forja && makepkg -si
```

## Compilarlos todos como repositorio de pacman

```bash
./build-all.sh            # o solo algunos: ./build-all.sh forja butaca
```

Deja los paquetes en `repo/`. Añade una vez al final de `/etc/pacman.conf`:

```ini
[zebus3d]
SigLevel = Optional TrustAll
Server = file:///home/zebus3d/github/pkgbuilds/repo
```

y desde entonces: `sudo pacman -Sy forja butaca …`. Al volver a ejecutar `./build-all.sh`,
`sudo pacman -Syu` los actualiza.

## En la ISO

En isobuilder, paso «Programas» → «Tus programas» → «Elegir carpeta…» y elige esta carpeta:
salen todas las recetas, cada una con dos casillas: «En la ISO» (se compila y va dentro) y
«Marcado de serie» (sale marcado en el instalador). `python-claude-agent-sdk` no sale en la
lista: entra sola si va Forja, que la necesita. `myprinter-ia` siempre sale desmarcado.

## Repositorio público (actualizaciones por internet)

Los programas públicos están compilados y firmados en la release
[`x86_64`](https://github.com/zebus3d/pkgbuilds/releases/tag/x86_64) de este repo. Ahí van
butaca, atalaya, myprinter, myprinter-ia, dolphin-video-tools, flextile y mmd-viewer.
**Forja, `python-claude-agent-sdk` y wpsradar no se publican**: su código es privado y solo
van en mis ISOs (se actualizan con `./build-all.sh forja wpsradar`).

Para publicar una versión nueva (compila y sube, sin preguntar nada):

```bash
./publish.sh              # o --no-build para subir lo que ya haya en repo/
```

Los sistemas instalados con la ISO de ThunderOS ya traen el repo. En cualquier otro Arch:

```bash
curl -LO https://raw.githubusercontent.com/zebus3d/pkgbuilds/main/zebus3d.gpg
sudo pacman-key --add zebus3d.gpg
sudo pacman-key --lsign-key 1ACDA386135CF21540973E76156927E2BC0FA4FA
```

y al final de `/etc/pacman.conf`:

```ini
[zebus3d]
SigLevel = Required DatabaseRequired
Server = https://github.com/zebus3d/pkgbuilds/releases/download/x86_64
```

La clave privada de firma («zebus3d pkgbuilds», sin contraseña) solo está en `~/.gnupg` del
equipo principal. Si se pierde, hay que crear otra, cambiar su huella en `publish.sh` y en
este README y sacar una ISO nueva.
