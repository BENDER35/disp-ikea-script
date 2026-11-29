# Guía didáctica (español)

Esta guía explica el script `ikea_csv.sh` desde cero, como si fuera la primera vez que usas una terminal.

## 1. Preparar el entorno

Necesitas tres herramientas:

| Herramienta | Para qué sirve | Cómo comprobarlo |
|---|---|---|
| `bash` | Ejecuta el script | `bash --version` |
| `node` + `npm` | Instalan el buscador `ikea-availability` | `node --version && npm --version` |
| `python3` | Convierte JSON a CSV | `python3 --version` |

Si falta `npm`, instala Node.js desde https://nodejs.org.

## 2. Descargar el proyecto

```bash
git clone https://github.com/BENDER35/disp-ikea-script.git
cd disp-ikea-script
chmod +x ikea_csv.sh
```

`chmod +x` da permiso de ejecución. Solo hace falta la primera vez.

## 3. Ejecutar el asistente

```bash
./ikea_csv.sh
```

La primera vez verás un mensaje parecido a:

```text
[info] Instalando ikea-availability-checker@2.2.1 con npm (puede tardar unos segundos)...
[info] Comando instalado correctamente: /usr/bin/ikea-availability
```

### Paso A: elegir el producto

Escribe el número de artículo de IKEA. Lo encuentras en la ficha del producto o en la URL:

```text
https://www.ikea.com/es/es/p/billy-estanteria-blanco-00263850/
                                                    ^^^^^^^^
```

También puedes pegar la URL completa: el script extrae los dígitos automáticamente. Para varios artículos, escribe `00263850,80213074`.

### Paso B: elegir el tipo de búsqueda

- **Opción 1 — país**: consulta todas las tiendas de ese país. Escribe `es`, `España`, `de` o `Germany`.
- **Opción 2 — provincia/ciudad/tienda**: escribe `Madrid`, `Berlin`, `Wien` o un código BU como `394`.

> IKEA no ofrece un filtro oficial por provincia. La opción 2 busca tiendas por nombre o ciudad. Si necesitas limitar a un país, usa la opción 1.

### Paso C: leer el resultado

```text
[ok] 7 filas guardadas en:
  /tu/carpeta/resultados/ikea_pais_es_20261129-103000.csv
  /tu/carpeta/resultados/ikea_pais_es_20261129-103000.json
```

Abre el CSV con Excel, LibreOffice Calc o Google Sheets. La codificación es UTF-8 con BOM, por lo que los acentos se ven bien en Excel.

## 4. Ejercicios guiados

1. Busca `BILLY` (`00263850`) en todas las tiendas de España.
2. Repite la búsqueda por ciudad escribiendo `Madrid`.
3. Compara ambos CSV: el primero tiene más filas porque cubre todo el país.
4. Cambia la carpeta de salida:

   ```bash
   IKEA_CSV_OUTPUT_DIR=$HOME/Descargas ./ikea_csv.sh
   ```

## 5. Entender la disponibilidad

| Estado | Significado |
|---|---|
| `in stock` | Hay unidades en la tienda. |
| `out of stock` | La tienda vende el producto, pero está agotado. |
| `order only` | No está en tienda, pero se puede pedir a domicilio. |
| `not sold` | No se vende en esa tienda. |

## 6. Problemas habituales

- **`npm: command not found`**: instala Node.js.
- **`No reconocí el producto`**: usa solo números (7-10 dígitos) o una URL válida.
- **`La consulta falló`**: revisa la conexión; los datos dependen de la API pública de IKEA.
- **`0 filas`**: el producto quizá no se vende en ese país o esa búsqueda de tienda no encontró coincidencias.

## 7. Comprobación rápida

Sin conexión puedes ejecutar las pruebas incluidas:

```bash
chmod +x tests/test_ikea_csv.sh tests/fakebin/ikea-availability
tests/test_ikea_csv.sh
```
