# disp-ikea-script

[Español](README.md) · [English](README_EN.md) · [Bable/Asturianu](README_AST.md) · [Guía ES](GUIA_DIDACTICA.md) · [Guía EN](GUIA_DIDACTICA_EN.md) · [Guía AST](GUIA_DIDACTICA_AST.md)

> Documentación en castellán, inglés y bable/asturianu.

## Descripción

Consultor interactivo de disponibilidad de productos IKEA que guarda los resultados en CSV. Utiliza l’ comando oficial de la comunidad ikea-availability, lo instala automáticamente si falta y permite buscar por país o por provincia/ciudad/tienda.

## Ficheros principales

- `ikea_csv.sh`
- `scripts/mirror-to-github.sh`
- `scripts/mirror-to-gitlab.sh`
- `tests/test_ikea_csv.sh`
- `tests/test_mirror.sh`


## Requisitos

- Git y un terminal con Bash (Linux, macOS o WSL).
- Python 3 o PowerShell, según el script.
- Permisos d’execución: `chmod +x *.sh`.

## Instalación

```bash
git clone https://github.com/BENDER35/disp-ikea-scrip.git
cd disp-ikea-scrip
chmod +x *.sh scripts/*.sh 2>/dev/null || true
```

## Usu

```bash
git clone https://github.com/BENDER35/disp-ikea-script.git
cd disp-ikea-script
chmod +x ikea_csv.sh
./ikea_csv.sh
Al terminar se crean dos ficheros en `resultados/`:
- `ikea_<modo>_<termino>_<fecha>.csv` → resultados listos para Excel/LibreOffice.
```

Usa siempres `--help` pa ver les opciones reales.

## Espeyu automáticu

Sincronización bidireccional GitHub ↔ GitLab con GitHub Actions y GitLab CI. Los tokens guárden(se) como secretos (`GITLAB_TOKEN` en GitHub, `GH_TOKEN` en GitLab).

- GitHub: `BENDER35/disp-ikea-scrip`
- GitLab: `BENDER_5000/disp-ikea-scrip`

Pa forzar una sincronización manual, executa `scripts/mirror-to-gitlab.sh` o `scripts/mirror-to-github.sh`.

## Llicencia

Mira el ficheru `LICENSE` del repositoriu.

## Usu en Windows

- **WSL2 (recomendáu):** executar `wsl --install`, abrir Ubuntu y executar los scripts `.sh` como en Linux.
- **PowerShell nativu:** los scripts d’espeyu tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "el-to-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si’l script principal ye solo Bash, executalu dende WSL o Git Bash.


## Usu n'Android

- **Termux (recomendáu):** instala Termux dende F-Droid y executa `pkg update && pkg install git openssh`; dempués clona’l repositoriu con `git clone <url>`.
- **Scripts d’espeyu pa Termux:** tan en `scripts/` col sufixu `.termux.sh`:

```bash
export GITLAB_TOKEN="el-to-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="el-to-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` orixinales tamién funcionen en Termux. Si una ferramienta rique escritoriu, usa `proot-distro install ubuntu`.


## Versión de Windows (.NET)

L’espeyu tamién ta implementáu en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "el-to-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino vienen configuraos en `mirror.json`; tamién puedes indicar `--repo=owner/name.git`.
