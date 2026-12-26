# VetZoo · Análisis de cobros veterinarios

[![Calidad de datos](https://github.com/frana00/crm-veterinario-docs/actions/workflows/calidad.yml/badge.svg?branch=main)](https://github.com/frana00/crm-veterinario-docs/actions/workflows/calidad.yml) · [Arquitectura y diccionario](docs/guia.md) · [Pruebas](tests/)

**¿Por qué aumentó el saldo pendiente si en junio entraron $360.000?**

Porque emitió más de lo que cobró. En esta simulación, la clínica empezó junio con $240.000 por cobrar y emitió otros $500.000. Al descontar lo recibido, cerró el mes con **$380.000 pendientes**. Tres comprobantes con pagos parciales explican más de la mitad de ese saldo.

**[Ver dashboard interactivo ↗](https://frana00.github.io/crm-veterinario-docs/)** · [Descargar proyecto Power BI (.zip)](https://github.com/frana00/crm-veterinario-docs/raw/refs/heads/main/Cobros-PowerBI.zip)

En el panel web, elige **junio** y filtra por **Pago parcial**. Abre cada comprobante para ver los abonos que explican los $210.000 pendientes en ese grupo. Puedes exportar la selección a CSV.

[SQL](cobros.sql) · [Análisis en Python](analisis.ipynb) · [Datos y reglas](#datos-y-reglas) · [English](#english)

[![Simulación en CLP. Junio de 2026 cierra con 380.000 pesos pendientes, de los cuales 160.000 corresponden a meses anteriores.](panel.png)](https://frana00.github.io/crm-veterinario-docs/)

> **Datos 100 % ficticios.** Creé este ejercicio independiente para ilustrar una decisión de gestión. Las cifras, los identificadores y las fechas son inventados. El panel web es independiente del proyecto de Power BI. Generé la imagen con Python. No es una captura del sistema de producción.

## Las preguntas y lo que encontré

| Pregunta | Resultado al 30 de junio | Qué haría |
|---|---:|---|
| ¿Cuánto falta en documentos con abonos? | $210.000 de $380.000 (55,3 %) | Incluir los tres pagos parciales en la revisión y reclamar solo la diferencia. |
| ¿Qué parte de la caja proviene de meses anteriores? | $80.000 de $360.000 (22,2 %) | Separar la recuperación de saldos antiguos de los cobros por documentos nuevos. |
| ¿Cuánto lleva más de 90 días abierto? | $30.000 en un documento | Comprobar las condiciones de pago antes de clasificarlo como vencido. |

**Dos formas de comprobar el cierre.** Del dinero ingresado, $280.000 corresponden a junio y $80.000 a meses anteriores. Por tanto, quedan $220.000 de junio y $160.000 anteriores. Juntos suman los mismos $380.000. El saldo parcial se superpone con ambos grupos y sumarlo otra vez duplicaría deuda.

## Mi conclusión

Antes del siguiente ciclo de cobro empezaría por los tres comprobantes con pagos parciales. Son más de la mitad del saldo y no aparecerían al revisar solo los documentos sin abonos.

**Lo que no puedo afirmar.** Los datos son ficticios, así que no dicen cuánto cobra una clínica real ni qué mejora aporta el CRM. Tampoco hay fechas de vencimiento. La antigüedad se cuenta desde la emisión.

## Cómo se relaciona con el CRM

Desarrollé un CRM veterinario que reúne agenda, fichas clínicas, presupuestos, comprobantes y pagos. El equipo puede revisar el resumen del mes, consultar el historial de abonos por comprobante y localizar saldos de meses anteriores. El sistema también permite generar informes semanales de actividad.

La aplicación usa React, TypeScript y PostgreSQL a través de Supabase, con integración de calendario y enlaces de pago. El código y los datos operativos son privados. Aquí documento el razonamiento y propongo una forma de reconstruir cierres históricos con un modelo independiente.

<details>
<summary><strong>Del registro al indicador</strong></summary>

1. Una atención puede dar lugar a un cobro. El análisis comienza en el comprobante y no requiere información clínica.
2. Cada abono tiene una fecha propia. Para medir ingresos de caja se usa esa fecha, aunque el comprobante sea de otro mes.
3. Para conocer el saldo en una fecha, primero se suman los abonos de cada documento hasta ese día. Después se restan de su importe original.
4. Una unión izquierda conserva los documentos sin pagos. Agrupar antes de unir evita que dos abonos dupliquen el importe emitido.

Ejemplo ficticio **D037**. Se emitió por $110.000 el 13 de junio y recibió $30.000 el día 14. Los $80.000 recibidos el 7 de julio completan el pago, pero el cierre de junio debe seguir mostrando $80.000 pendientes.

</details>

## Reproducir el análisis

**SQLite.** [cobros.sql](cobros.sql) crea dos tablas y tres vistas e incorpora todas las filas de prueba. Desde la carpeta descargada, con SQLite 3.25 o superior, ejecuta el archivo en una base nueva en memoria.

~~~sh
sqlite3 -header -column :memory: < cobros.sql
~~~

La primera consulta devuelve los seis [cierres esperados](cierres.csv). La segunda agrupa el saldo por antigüedad. La última solo devuelve filas si encuentra incidencias.

**Python.** Abre [analisis.ipynb](analisis.ipynb) en Jupyter junto a los dos CSV de entrada y el script SQL. El notebook incluye resultados, gráfico y comprobaciones de concordancia entre pandas y SQLite. Probado con Python 3.10, pandas 2.2 y Matplotlib 3.10.

**Power BI.** Descarga y descomprime [Cobros-PowerBI.zip](https://github.com/frana00/crm-veterinario-docs/raw/refs/heads/main/Cobros-PowerBI.zip). Conserva las carpetas juntas, abre `Cobros.pbip` en Power BI Desktop con soporte para proyectos y pulsa **Actualizar**. Incluye los seis cierres en Power Query, dos gráficos y una tabla. Las medidas de saldo usan el último cierre del período seleccionado. Se validaron los archivos de definición del informe contra esquemas de Microsoft. La apertura en Desktop queda por comprobar.

## Datos y reglas

| Archivo | Unidad de análisis | Campos |
|---|---|---|
| [documentos.csv](documentos.csv) | 40 comprobantes ficticios | `documento` identifica el cobro. `emision` indica la fecha. `importe_clp` es el valor original. `situacion` distingue emitidos, borradores y anulados. |
| [pagos.csv](pagos.csv) | 44 abonos ficticios | `pago` identifica el movimiento. `documento` vincula el abono. `fecha_pago` y `abono_clp` indican cuándo y cuánto se recibió. |
| [cierres.csv](cierres.csv) | Un registro por fin de mes | `fin` es el corte inclusivo. `emitido` y `caja` son movimientos del mes. `recuperado` es la parte de caja que corresponde a meses previos. |
| Cierres · saldos | Importes abiertos al corte | `saldo` incluye toda la cartera. `saldo_anterior` corresponde a emisiones previas al mes. `saldo_parcial` incluye solo importes pendientes con algún abono. |

- **Alcance.** Enero a junio de 2026, sin deuda inicial. Importes enteros en pesos chilenos. Los 36 documentos emitidos entran en el cálculo. Quedan fuera dos borradores y dos anulados.
- **Calidad.** Se comprueban claves únicas, referencias, montos positivos, fechas, sobrepagos y conciliación de los seis cierres. Los saldos de distintos meses no se suman.
- **Límites.** No se modelan devoluciones, cambios de estado históricos ni vencimientos. La antigüedad se cuenta desde la emisión. El ejercicio no estima ingresos reales ni mejoras atribuibles al CRM.

## English

[Explore the web dashboard (Spanish)](https://frana00.github.io/crm-veterinario-docs/) · [Download the Power BI project (.zip)](https://github.com/frana00/crm-veterinario-docs/raw/refs/heads/main/Cobros-PowerBI.zip)

**Veterinary receivables · SQL, Python and Power BI.** I developed a veterinary CRM that tracks billing and partial payments. This independent exercise uses fictional records to distinguish cash received during a month from balances outstanding at month-end.

The simulated clinic collected CLP 360,000 in June, including CLP 80,000 from earlier months. At closing, three partially paid documents accounted for 55.3% of the CLP 380,000 balance. Reviewing only documents with no payments would miss those three balances.

The [SQL script](cobros.sql) runs in memory. The [notebook](analisis.ipynb) independently reproduces all six monthly closes and checks that a July payment does not change June's balance. The [Power BI project](https://github.com/frana00/crm-veterinario-docs/raw/refs/heads/main/Cobros-PowerBI.zip) uses embedded synthetic aggregates. Desktop rendering is unverified.

---

[Fran · Perfil y otros proyectos](https://github.com/frana00)
