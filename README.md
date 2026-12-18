# pkgbuilds

Recetas de paquete de Arch (PKGBUILD) de mis programas, y su **repositorio de pacman público y
firmado**, para meterlos en mi distro con [isobuilder](https://github.com/zebus3d/isobuilder)
y que los equipos instalados se actualicen con `pacman -Syu`.

> **No borres esta carpeta.** De aquí salen los programas propios de la ISO de ThunderOS:
> isobuilder la tiene elegida en «Programas» y compila estas recetas al crear la ISO. Si la
> borras de `~/github`, se recupera con `git clone git@github.com:zebus3d/pkgbuilds.git`.

## Los paquetes

| Paquete | Qué es | Repo público |
|---|---|---|
| `butaca` | Series y películas, con reproductor y envío a la tele | sí |
| `atalaya` | Auditoría de seguridad: procesos, red y autoarranque | sí |
| `myprinter` | Imprimir fotos a medida | sí |
| `myprinter-ia` | Opcional: ampliar fotos con IA (~26 MB); sale de la receta de `myprinter` | sí |
| `dolphin-video-tools` | Menús de clic derecho de Dolphin para vídeo, y el visor seqview | sí |
| `flextile` | Script de KWin de mosaico automático (activar con `flextile-setup install`) | sí |
| `mmd-viewer` | Visor de Markdown como la vista previa de VS Code (de mi hermano, `homeless3d`, MIT) | sí |
| `forja` | Desarrollo de addons de Blender con Claude Code | **no, nunca** |
| `python-claude-agent-sdk` | Librería de Forja (no está en los repos de Arch) | **no** (solo la usa Forja) |
| `wpsradar` | Auditoría WPS de tus propias redes Wi-Fi | **no, nunca** |

Cada receta coge el código de la rama `main` de su repo de GitHub (lo último que se haya
subido), no de las carpetas locales. **Antes de compilar o publicar, haz push del programa.**

Forja y wpsradar son privados: sus recetas se ven aquí, pero su código está en repos privados
(`git+ssh`), así que nadie más puede compilarlos ni instalarlos. Solo van en mis ISOs.

## Cómo encaja todo

```
 repos de cada programa (rama main)
            │
            ▼
 recetas de esta carpeta ──► isobuilder (al crear la ISO) ──► ISO de ThunderOS
            │                  compila TODAS las elegidas,      lleva todo dentro: se
            │                  también Forja y wpsradar         instala sin internet
            ▼
 ./publish.sh ──► release «x86_64» de este repo ──► equipos instalados con la ISO:
 compila, firma y sube   (solo los públicos)          pacman -Syu los actualiza
```

- **La ISO** no depende de GitHub: lleva sus propios paquetes compilados.
- **Los equipos instalados** traen la sección `[zebus3d]` en `/etc/pacman.conf` y la clave en
  el llavero de pacman (lo hace el instalador). Desde ahí, los programas públicos se
  actualizan como cualquier otro paquete.
- **Forja y wpsradar** se quedan en la versión de la ISO; en mis equipos se actualizan a mano
  (ver más abajo).
- Solo las ISOs construidas desde el 18-12-2026 traen el repo. Los equipos instalados con una
  anterior hay que configurarlos a mano (ver «Usar el repo en cualquier Arch»).

## Lo que hace falta para compilar y publicar

En el equipo desde el que publiques:

```bash
sudo pacman -S --needed base-devel git rust github-cli
gh auth status            # sesión de GitHub como zebus3d (si no: gh auth login)
ssh -T git@github.com     # acceso por SSH: las recetas privadas bajan el código así
gpg --list-secret-keys 1ACDA386135CF21540973E76156927E2BC0FA4FA   # la clave de firma
```

Si falta la clave de firma, impórtala de la copia (ver «La clave de firma»).

## Tareas habituales

### He cambiado un programa público y quiero que les llegue a todos

1. Haz push del programa a `main` en su repo.
2. Aquí:
   ```bash
   cd ~/github/pkgbuilds
   ./publish.sh butaca       # el que ha cambiado (o varios); sin nombres, recompila todos
   ```
3. Los equipos lo reciben con el siguiente `sudo pacman -Syu`.

`./publish.sh butaca` compila solo ese, pero sube **todos** los públicos que haya en `repo/`.
En un equipo donde `repo/` esté vacío (otro ordenador, o tras clonar), ejecútalo sin nombres
la primera vez: compila todos.

La versión de cada paquete sale sola del commit (`r16.3c05559` = 16 commits, el último
3c05559), así que no hay que tocar la receta. Si un cambio es solo de la receta (no del
programa), sube `pkgrel=` en el PKGBUILD para que pacman lo vea como versión nueva.

### He cambiado Forja o wpsradar

No se publican. En cada equipo mío donde los use:

```bash
cd ~/github/pkgbuilds
./build-all.sh forja                              # o wpsradar
sudo pacman -U repo/forja-*.pkg.tar.zst
```

(Forja necesita también `python-claude-agent-sdk`: `./build-all.sh python-claude-agent-sdk`
y `sudo pacman -U repo/python-claude-agent-sdk-*.pkg.tar.zst`, si no está ya.)

### Añadir un programa nuevo

1. Carpeta nueva con el nombre del paquete y su `PKGBUILD` (copia una parecida: `butaca` si
   es Python con PySide6, `mmd-viewer` si es Rust). Si lleva lanzador, su `.desktop` al lado.
2. Pruébala: `cd nuevo && makepkg -si`.
3. Añádelo a la lista `all` de `build-all.sh` (después de lo que necesite para instalarse).
4. ¿Público? Añádelo a la lista `public` de `publish.sh` y ejecuta `./publish.sh nuevo`.
5. Añade su fila a la tabla de arriba.
6. En isobuilder, «Programas» → «Tus programas»: márcalo «En la ISO» (y «Marcado de serie» si
   quieres). Va en la próxima ISO.
7. Commit y push de esta carpeta.

### Dejar de publicar uno

Quítalo de `public` en `publish.sh` y ejecuta `./publish.sh --no-build`: se borra de la
release. Los equipos que ya lo tienen se quedan con su versión (pacman no lo desinstala).

### Sacar una ISO nueva

Desde isobuilder (`isobuilder build ~/isobuilder/thunderos/distro.toml` o la ventana). Compila
de nuevo todas las recetas elegidas. El repo público ya está en el `distro.toml`, en `[own]`:

```toml
remote_name = "zebus3d"
remote_url = "https://github.com/zebus3d/pkgbuilds/releases/download/x86_64"
remote_key = "~/github/pkgbuilds/zebus3d.gpg"
```

## Usar el repo en cualquier Arch

(Los equipos instalados con una ISO de ThunderOS desde el 18-12-2026 ya lo traen.)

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

Después: `sudo pacman -Sy butaca` (o el que sea), y se actualizan con `sudo pacman -Syu`.

## La clave de firma

Todos los paquetes y la base de datos van firmados con la clave «zebus3d pkgbuilds»
(huella `1ACDA386135CF21540973E76156927E2BC0FA4FA`, ed25519, sin contraseña, solo firma).
La parte pública es `zebus3d.gpg`, en este repo. La privada solo está en `~/.gnupg` del
equipo principal.

**Guarda una copia de la privada fuera del equipo** (un USB; nunca en GitHub ni en la nube):

```bash
gpg --export-secret-keys --armor 1ACDA386135CF21540973E76156927E2BC0FA4FA > zebus3d-firma.asc
```

Para publicar desde otro equipo, o tras reinstalar: `gpg --import zebus3d-firma.asc`.

**Si se pierde sin copia:**
1. Crear otra:
   `gpg --batch --pinentry-mode loopback --passphrase '' --quick-gen-key "zebus3d pkgbuilds <zebus3d@users.noreply.github.com>" ed25519 sign never`
2. Poner la huella nueva (`gpg --list-secret-keys "zebus3d pkgbuilds"`) en `key=` de
   `publish.sh` y en este README.
3. `./publish.sh` (exporta la pública nueva a `zebus3d.gpg`), commit y push.
4. Sacar una ISO nueva.
5. En los equipos ya instalados, repetir los tres comandos de «Usar el repo en cualquier
   Arch» con la clave nueva; si no, `pacman -Syu` falla con «firma no válida».

**Si alguien pudiera tener una copia** (equipo robado, la subiste por error): lo mismo que si
se pierde, y además quita la vieja de los equipos: `sudo pacman-key --delete 1ACDA386135CF21540973E76156927E2BC0FA4FA`.

## Comprobar que el repo funciona

```bash
pacman -Sl zebus3d                 # en un equipo con el repo: lista lo publicado
gh release view x86_64             # lo que hay subido
```

O sin tener el repo configurado (descarga sin sesión, como pacman):

```bash
cd "$(mktemp -d)"
curl -sfLO https://github.com/zebus3d/pkgbuilds/releases/download/x86_64/zebus3d.db
curl -sfLO https://github.com/zebus3d/pkgbuilds/releases/download/x86_64/zebus3d.db.sig
gpg --verify zebus3d.db.sig zebus3d.db       # «Firma correcta de zebus3d pkgbuilds»
tar -tf zebus3d.db | cut -d/ -f1 | sort -u   # paquetes y versiones (Forja y wpsradar, NO)
```

## Problemas

| Qué pasa | Por qué y qué hacer |
|---|---|
| `publish.sh`: «No está la clave de firma» | Este equipo no la tiene: `gpg --import zebus3d-firma.asc` |
| `publish.sh`: «no es público» | Ese paquete no está en la lista `public`. Forja y wpsradar no se publican nunca |
| `publish.sh`: «No está compilado … en repo/» | Se pidió uno solo y faltan los demás en `repo/`: `./publish.sh` sin nombres |
| makepkg: «Permission denied (publickey)» al bajar el código | Sin acceso SSH a GitHub en este equipo (`ssh -T git@github.com`) |
| `gh`: error de autenticación | `gh auth login` con la cuenta zebus3d |
| pacman: «firma no válida» o «clave desconocida» | Al equipo le falta la clave (o es una vieja): los comandos de «Usar el repo en cualquier Arch» |
| pacman: «el paquete local es más reciente» | La ISO llevaba una versión más nueva que la publicada. Inofensivo; se arregla con `./publish.sh` |
| `yay -Syu`: «forja/wpsradar no está en AUR» | Normal: no vienen de ningún repo. Inofensivo |
| `pacman -Syu` no ve una versión que acabo de publicar | `sudo pacman -Syu` vuelve a bajar la base de datos; si aun así no, mira `gh release view x86_64` |

## Archivos

| Archivo | Para qué |
|---|---|
| `*/PKGBUILD` | La receta de cada paquete |
| `build-all.sh` | Compila recetas en `repo/` (y su base de datos `zebus3d-local`, solo para este equipo) |
| `publish.sh` | Compila los públicos, los firma y los sube a la release `x86_64` |
| `zebus3d.gpg` | Clave pública que firma el repo (la usan isobuilder y los equipos) |
| `repo/`, `repo-public/` | Lo compilado; no van a git |
