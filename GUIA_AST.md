# Guía didáctica (bable / asturianu)

Esta guía esplica'l script `ikea_csv.sh` pasu a pasu, como si fora la primer vegada que uses una terminal.

## 1. Prepara l'ambiente

| Ferramienta | Pa qué sirve | Cómo comprobala |
|---|---|---|
| `bash` | Executa'l script | `bash --version` |
| `node` + `npm` | Instalen `ikea-availability` | `node --version && npm --version` |
| `python3` | Convierte'l JSON en CSV | `python3 --version` |

Si nun tienes `npm`, instala Node.js dende https://nodejs.org.

## 2. Baxa'l proyeutu

```bash
git clone https://github.com/BENDER35/disp-ikea-script.git
cd disp-ikea-script
chmod +x ikea_csv.sh
```

`chmod +x` da permisu d'execución. Namás lo precises la primer vegada.

## 3. Executa l'asistente

```bash
./ikea_csv.sh
```

La primer vegada verás daqué asina:

```text
[info] Instalando ikea-availability-checker@2.2.1 con npm (puede tardar unos segundos)...
[info] Comando instalado correctamente: /usr/bin/ikea-availability
```

### Pasu A: elige'l productu

Escribi'l númberu d'artículu d'IKEA. Atópalo na ficha del productu o na URL:

```text
https://www.ikea.com/es/es/p/billy-estanteria-blanco-00263850/
                                                    ^^^^^^^^
```

Tamién puedes pegar la URL entera: el script saca los díxitos solo. Pa dellos artículos, escribe `00263850,80213074`.

### Pasu B: elige la busca

- **Opción 1 — país**: consulta toles tiendes d'esi país. Escribi `es`, `España`, `de` o `Germany`.
- **Opción 2 — provincia/ciudá/tienda**: escribe `Madrid`, `Berlin`, `Xixón` o un códigu BU como `394`.

> IKEA nun tien un filtru oficial por provincia. La opción 2 busca tiendes pol nome o la ciudá. Si quies toles tiendes d'un país, usa la opción 1.

### Pasu C: llei'l resultáu

```text
[ok] 7 filas guardadas en:
  /to/carpeta/resultados/ikea_pais_es_20261129-103000.csv
  /to/carpeta/resultados/ikea_pais_es_20261129-103000.json
```

Abre'l CSV con Excel, LibreOffice Calc o Google Sheets. Va en UTF-8 con BOM, polo que los acentos vense bien n'Excel. El ficheru `.json` guarda la respuesta orixinal por si hay que revisala.

## 4. Exercicios guíaos

1. Busca `BILLY` (`00263850`) en toles tiendes d'España.
2. Repite la busca pola opción 2 y escribe `Madrid`.
3. Compara los dos CSV: el primeru tien más files porque cubre tol país.
4. Camuda la carpeta de salida:

   ```bash
   IKEA_CSV_OUTPUT_DIR=$HOME/Descargas ./ikea_csv.sh
   ```

## 5. Qué significa la disponibilidá

| Estáu | Qué quier dicir |
|---|---|
| `in stock` | Hai unidaes na tienda. |
| `out of stock` | La tienda vende'l productu, pero ta ensin stock. |
| `order only` | Nun se vende na tienda, pero puedes pidilo a casa. |
| `not sold` | Nun se vende nesa tienda. |

## 6. Problemes habituales

- **`npm: command not found`**: instala Node.js.
- **`No reconocí el producto`**: usa namás númberos (7-10 díxitos) o una URL válida.
- **`La consulta falló`**: mira la conexón; los datos vienen de l'API pública d'IKEA.
- **`0 filas`**: quizá'l productu nun se vende nesi país o la busca de tienda nun atopó nada.

## 7. Comprobación rápida

Puedes executar les pruebes ensin internet:

```bash
chmod +x tests/test_ikea_csv.sh tests/fakebin/ikea-availability
tests/test_ikea_csv.sh
```
