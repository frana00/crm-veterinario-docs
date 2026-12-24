# Clínica veterinaria · Cómo se reconstruye un cierre

[Inicio](../README.md) · [SQL](../cobros.sql) · [Pruebas](../tests/test_cobros.py)

## Flujo de datos

```mermaid
flowchart LR
    A[Documentos y pagos ficticios] --> B[CSV]
    A --> C[Tablas de SQLite]
    A --> D[Datos del panel web]
    C --> E[Cartera por documento y cierre]
    E --> F[Resumen mensual]
    B --> G[Recálculo en Python]
    G --> H[Conciliación]
    F --> H
    I[cierres.csv] --> H
```

El panel incluye su propia copia de las filas para funcionar sin servidor. Las pruebas comparan los registros incrustados con los CSV y con SQLite. La cartera se recalcula también en Python desde los CSV para tener una verificación independiente.

## Diccionario

| Archivo o vista | Campos | Interpretación |
|---|---|---|
| documentos.csv | documento, emision, importe_clp, situacion | Identificador único, fecha ISO, monto original entero en CLP y estado. Solo los emitidos entran en cartera. |
| pagos.csv | pago, documento, fecha_pago, abono_clp | Identificador del movimiento, referencia al documento, fecha ISO y monto positivo en CLP. Varios abonos pueden referirse al mismo documento. |
| cartera | inicio, fin, documento, emision, importe_clp | Una fila por documento emitido hasta el último día del mes, incluido. |
| cartera | abonado_clp, saldo_clp, dias | Suma de abonos al cierre, importe restante y días desde la emisión. La antigüedad no determina mora. |
| cierres.csv | fin, emitido, caja, recuperado | Fecha final, importes emitidos en el mes, abonos recibidos en el mes y parte de la caja correspondiente a documentos anteriores. |
| cierres.csv | saldo, saldo_anterior, saldo_parcial | Cartera total, parte de meses previos y parte con algún abono. Los dos subconjuntos pueden coincidir. |

## Comprobaciones

Ejecuta `python3 -m unittest discover -s tests -v` desde la raíz con Python 3.11. Solo se usa la biblioteca estándar. La base se crea en memoria.

- Para cada mes, apertura más emisión menos caja debe coincidir con el saldo final. La apertura de enero es cero.
- Para D037, mover el abono de julio al 30 de junio en una copia temporal reduce el saldo de junio de $80.000 a cero. Se comprueba así que el corte incluye el último día.
- Si una prueba falla, revisa la referencia del documento, el estado y las fechas antes de actualizar los agregados. No edites el saldo para forzar el cierre.

Las pruebas cubren el modelo SQL, los archivos de datos y la copia web. La ejecución del notebook y la visualización en Power BI Desktop se revisan por separado.
