# Mirror Status
- GitHub: https://github.com/BENDER35/disp_ikea_script
- GitLab: https://gitlab.com/BENDER_5000/disp_ikea_script

This project is mirrored between GitHub and GitLab for backup and accessibility.


Consultor interactivo de disponibilidad de productos IKEA que guarda los resultados en **CSV**. Utiliza el comando oficial de la comunidad [`ikea-availability`](https://www.npmjs.com/package/ikea-availability-checker), lo instala automáticamente si falta y permite buscar por **país** o por **provincia/ciudad/tienda**.

> Proyecto no afiliado a IKEA. IKEA® es marca registrada de Inter-IKEA Systems B.V.

## Enlaces

- GitHub: https://github.com/BENDER35/disp-ikea-script
- GitLab (espejo): https://gitlab.com/BENDER_5000/disp-ikea-script
- Guía didáctica: [Español](GUIA_ES.md) · [English](GUIA_EN.md) · [Bable/Asturianu](GUIA_AST.md)

## Requisitos

- `bash`
- `node` y `npm` (para instalar `ikea-availability-checker`)
- `python3` (para convertir la respuesta JSON a CSV)

## Uso rápido

```bash
git clone https://github.com/BENDER35/disp-ikea-script.git
cd disp-ikea-script
chmod +x ikea_csv.sh
./ikea_csv.sh
```

El asistente pregunta:

1. **Producto**: número de artículo de IKEA (por ejemplo `00263850`), varias IDs separadas por coma o una URL de producto de ikea.com.
2. **Modo de búsqueda**: `1` para país o `2` para provincia/ciudad/tienda.
3. **Valor**: país (`es`, `España`, `Germany`, …) o texto de provincia/ciudad (`Madrid`, `Berlin`, `394`, …).

Ejemplo de sesión:

```text
1) Producto de IKEA (ID, varios IDs separados por coma o URL del producto): https://www.ikea.com/es/es/p/billy-estanteria-blanco-00263850/
2) ¿Cómo quieres buscar?
   1) Por país (por ejemplo: es, España, Germany)
   2) Por provincia / ciudad / nombre de tienda (por ejemplo: Madrid, Berlin, 394)
Elige 1 o 2: 2
Escribe la provincia, ciudad o tienda (o su código BU): Madrid
```

Al terminar se crean dos ficheros en `resultados/`:

- `ikea_<modo>_<termino>_<fecha>.csv` → resultados listos para Excel/LibreOffice.
- `ikea_<modo>_<termino>_<fecha>.json` → respuesta original, útil para depurar.

La carpeta se puede cambiar con:

```bash
IKEA_CSV_OUTPUT_DIR=/tmp/mis-resultados ./ikea_csv.sh
```

## Instalación del comando

El script comprueba si `ikea-availability` está disponible. Si no, ejecuta:

```bash
npm install -g ikea-availability-checker@2.2.1
```

Si la instalación global no expone el binario (permisos de usuario), instala una copia local en `${XDG_DATA_HOME:-$HOME/.local/share}/ikea-availability-checker` y usa esa ruta.

Instalación manual alternativa:

```bash
npm install -g ikea-availability-checker
ikea-availability --help
```

## Columnas del CSV

| Columna | Descripción |
|---|---|
| `fecha_consulta` | Momento en que IKEA actualizó el dato (ISO 8601). |
| `producto` | ID del artículo consultado. |
| `modo_busqueda` | `pais` o `provincia-ciudad`. |
| `termino_busqueda` | Valor tecleado por la persona usuaria. |
| `codigo_pais` / `pais` | País de la tienda. |
| `codigo_tienda` / `tienda` | Código BU y nombre de la tienda. |
| `stock` | Unidades disponibles. |
| `probabilidad` | `HIGH_IN_STOCK`, `LOW_IN_STOCK`, `OUT_OF_STOCK` o vacío. |
| `fecha_reposicion` | Fecha estimada de reposición, si IKEA la informa. |
| `disponibilidad` | `in stock`, `out of stock`, `order only` o `not sold`. |
| `in_range` / `home_delivery_in_range` | Indicadores usados para calcular `disponibilidad`. |

### Sobre la «provincia»

`ikea-availability` **no tiene un filtro oficial por provincia**. La opción `2` busca tiendas cuyo nombre coincida con el texto tecleado (por ejemplo `Madrid`) o directamente un código BU. Es una búsqueda de tienda/ciudad, no un filtro administrativo.

## Pruebas

```bash
chmod +x tests/test_ikea_csv.sh tests/fakebin/ikea-availability
tests/test_ikea_csv.sh
```

Las pruebas usan un doble de `ikea-availability`, por lo que no necesitan red. También hay workflows en GitHub Actions y GitLab CI que ejecutan `bash -n`, `shellcheck` y las pruebas.

## Espejo bidireccional

- GitHub -> GitLab: `.github/workflows/mirror-to-gitlab.yml` usa el secreto `GITLAB_TOKEN`.
- GitLab -> GitHub: `.gitlab-ci.yml` usa la variable enmascarada `GH_TOKEN` y `scripts/mirror-to-github.sh`.
- Ambos empujan únicamente `refs/heads/*` y `refs/tags/*` con `--force --prune` (evitando refs remotos ocultos). Los mensajes que contienen `[mirror-skip]` evitan reenvíos.

Para recrear los secretos:

```bash
# GitHub: token de proyecto de GitLab con permiso write_repository
gh secret set GITLAB_TOKEN --repo BENDER35/disp-ikea-script

# GitLab: token de GitHub con permiso repo
glab variable create GH_TOKEN --repo BENDER_5000/disp-ikea-script --masked
```

## Release

Los paquetes ZIP publicados se generan con el contenido seguimiento del repositorio (sin `.git`) y se adjuntan a la release de GitHub. Consulta `gh release view --repo BENDER35/disp-ikea-script`.

## Licencia

MIT. Consulta [LICENSE](LICENSE).

## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`ikea_csv.sh`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/disp-ikea-script.cmd` / `windows/disp-ikea-script.ps1` | `powershell -ExecutionPolicy Bypass -File windows\disp-ikea-script.ps1 --list` · `windows\disp-ikea-script.cmd` |
| Android (APK) | `android/disp-ikea-script.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/disp-ikea-script.sh` | `bash termux/disp-ikea-script.sh --install` · `bash termux/disp-ikea-script.sh --list` · `bash termux/disp-ikea-script.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/disp-ikea-script · GitLab: https://gitlab.com/BENDER_5000/disp-ikea-script
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->
