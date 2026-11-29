# Beginner's guide (English)

This guide walks through `ikea_csv.sh` step by step, assuming this is your first time using a terminal.

## 1. Prepare your environment

| Tool | Why you need it | Check |
|---|---|---|
| `bash` | Runs the script | `bash --version` |
| `node` + `npm` | Installs `ikea-availability` | `node --version && npm --version` |
| `python3` | Converts JSON to CSV | `python3 --version` |

If `npm` is missing, install Node.js from https://nodejs.org.

## 2. Download the project

```bash
git clone https://github.com/BENDER35/disp-ikea-script.git
cd disp-ikea-script
chmod +x ikea_csv.sh
```

`chmod +x` marks the file as executable. You only need to do it once.

## 3. Run the assistant

```bash
./ikea_csv.sh
```

On the first run you will see something like:

```text
[info] Installing ikea-availability-checker@2.2.1 with npm (this may take a few seconds)...
[info] Command installed successfully: /usr/bin/ikea-availability
```

### Step A: choose a product

Enter the IKEA article number. You can find it on the product page or in the URL:

```text
https://www.ikea.com/us/en/p/billy-bookcase-white-00263850/
                                                 ^^^^^^^^
```

You may paste the whole URL; the script extracts the digits. For several articles use `00263850,80213074`.

### Step B: choose the search mode

- **Option 1 — country**: query every store in that country. Type `es`, `Spain`, `de` or `Germany`.
- **Option 2 — province/city/store**: type `Madrid`, `Berlin`, `Wien` or a BU code such as `394`.

> `ikea-availability` has no official province filter. Option 2 matches store names and cities. Use option 1 if you need country-wide results.

### Step C: read the output

```text
[ok] 7 rows saved to:
  /your/folder/results/ikea_pais_es_20261129-103000.csv
  /your/folder/results/ikea_pais_es_20261129-103000.json
```

Open the CSV in Excel, LibreOffice Calc or Google Sheets. It is UTF-8 with BOM, so accented characters display correctly in Excel. The JSON file keeps the raw API response for debugging.

## 4. Guided exercises

1. Search for `BILLY` (`00263850`) in all Spanish stores.
2. Repeat using option 2 and type `Madrid`.
3. Compare both CSV files: the first has more rows because it covers the whole country.
4. Change the output folder:

   ```bash
   IKEA_CSV_OUTPUT_DIR=$HOME/Downloads ./ikea_csv.sh
   ```

## 5. Availability values

| Value | Meaning |
|---|---|
| `in stock` | Units are available in the store. |
| `out of stock` | The store sells the product, but it is temporarily empty. |
| `order only` | Not sold in-store, but available for home delivery. |
| `not sold` | Not sold at that location. |

## 6. Troubleshooting

- **`npm: command not found`**: install Node.js.
- **`Product not recognized`**: enter 7-10 digits or a valid product URL.
- **`Query failed`**: check your connection; data comes from IKEA's public API.
- **`0 rows`**: the product may not be sold in that country, or the store search found no matches.

## 7. Quick check

You can run the offline test suite:

```bash
chmod +x tests/test_ikea_csv.sh tests/fakebin/ikea-availability
tests/test_ikea_csv.sh
```
