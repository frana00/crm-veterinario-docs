-- SQLite 3. Unidades enteras en CLP. Todas las filas son ficticias.
-- Se puede ejecutar en una base vacía. No requiere archivos externos.
PRAGMA foreign_keys = ON;
BEGIN;
CREATE TABLE documentos (
  documento TEXT PRIMARY KEY NOT NULL, emision TEXT NOT NULL,
  importe_clp INTEGER NOT NULL CHECK (importe_clp > 0),
  situacion TEXT NOT NULL CHECK (situacion IN ('emitido','borrador','anulado'))
);
CREATE TABLE pagos (
  pago TEXT PRIMARY KEY NOT NULL, documento TEXT NOT NULL REFERENCES documentos,
  fecha_pago TEXT NOT NULL, abono_clp INTEGER NOT NULL CHECK (abono_clp > 0)
);
INSERT INTO documentos VALUES
('D001', '2026-01-02', 40000, 'emitido'),
('D002', '2026-01-05', 60000, 'emitido'),
('D003', '2026-01-09', 50000, 'emitido'),
('D004', '2026-01-13', 70000, 'emitido'),
('D005', '2026-01-18', 30000, 'emitido'),
('D006', '2026-01-24', 50000, 'emitido'),
('D007', '2026-01-27', 55000, 'anulado'),
('D008', '2026-02-02', 60000, 'emitido'),
('D009', '2026-02-05', 40000, 'emitido'),
('D010', '2026-02-09', 80000, 'emitido'),
('D011', '2026-02-13', 90000, 'emitido'),
('D012', '2026-02-18', 30000, 'emitido'),
('D013', '2026-02-24', 60000, 'emitido'),
('D014', '2026-03-02', 50000, 'emitido'),
('D015', '2026-03-05', 70000, 'emitido'),
('D016', '2026-03-09', 90000, 'emitido'),
('D017', '2026-03-13', 90000, 'emitido'),
('D018', '2026-03-18', 50000, 'emitido'),
('D019', '2026-03-24', 70000, 'emitido'),
('D020', '2026-03-26', 40000, 'borrador'),
('D021', '2026-04-02', 80000, 'emitido'),
('D022', '2026-04-05', 50000, 'emitido'),
('D023', '2026-04-09', 60000, 'emitido'),
('D024', '2026-04-13', 80000, 'emitido'),
('D025', '2026-04-18', 60000, 'emitido'),
('D026', '2026-04-24', 50000, 'emitido'),
('D027', '2026-05-02', 50000, 'emitido'),
('D028', '2026-05-05', 80000, 'emitido'),
('D029', '2026-05-09', 70000, 'emitido'),
('D030', '2026-05-13', 100000, 'emitido'),
('D031', '2026-05-18', 70000, 'emitido'),
('D032', '2026-05-24', 80000, 'emitido'),
('D033', '2026-05-27', 55000, 'anulado'),
('D034', '2026-06-02', 70000, 'emitido'),
('D035', '2026-06-05', 90000, 'emitido'),
('D036', '2026-06-09', 60000, 'emitido'),
('D037', '2026-06-13', 110000, 'emitido'),
('D038', '2026-06-18', 80000, 'emitido'),
('D039', '2026-06-24', 90000, 'emitido'),
('D040', '2026-06-26', 40000, 'borrador');
INSERT INTO pagos VALUES
('P001', 'D001', '2026-01-02', 40000),
('P002', 'D002', '2026-01-07', 60000),
('P003', 'D003', '2026-01-09', 20000),
('P004', 'D003', '2026-01-14', 30000),
('P005', 'D004', '2026-01-14', 30000),
('P006', 'D004', '2026-02-06', 40000),
('P007', 'D006', '2026-02-06', 50000),
('P008', 'D008', '2026-02-02', 60000),
('P009', 'D009', '2026-02-07', 40000),
('P010', 'D010', '2026-02-09', 20000),
('P011', 'D010', '2026-02-14', 60000),
('P012', 'D011', '2026-02-14', 30000),
('P013', 'D011', '2026-03-09', 60000),
('P014', 'D012', '2026-02-28', 30000),
('P015', 'D013', '2026-03-09', 60000),
('P016', 'D014', '2026-03-02', 50000),
('P017', 'D015', '2026-03-07', 70000),
('P018', 'D016', '2026-03-09', 20000),
('P019', 'D016', '2026-03-14', 70000),
('P020', 'D017', '2026-03-14', 30000),
('P021', 'D017', '2026-04-06', 60000),
('P022', 'D018', '2026-03-28', 50000),
('P023', 'D019', '2026-04-06', 70000),
('P024', 'D021', '2026-04-02', 80000),
('P025', 'D022', '2026-04-07', 50000),
('P026', 'D023', '2026-04-09', 20000),
('P027', 'D023', '2026-04-14', 40000),
('P028', 'D024', '2026-04-14', 30000),
('P029', 'D024', '2026-05-07', 50000),
('P030', 'D026', '2026-05-07', 50000),
('P031', 'D027', '2026-05-02', 50000),
('P032', 'D028', '2026-05-07', 80000),
('P033', 'D029', '2026-05-09', 20000),
('P034', 'D029', '2026-05-14', 50000),
('P035', 'D030', '2026-05-14', 30000),
('P036', 'D031', '2026-05-28', 70000),
('P037', 'D032', '2026-06-06', 80000),
('P038', 'D034', '2026-06-02', 70000),
('P039', 'D035', '2026-06-07', 90000),
('P040', 'D036', '2026-06-09', 20000),
('P041', 'D036', '2026-06-14', 40000),
('P042', 'D037', '2026-06-14', 30000),
('P043', 'D037', '2026-07-07', 80000),
('P044', 'D039', '2026-06-26', 30000);

-- El corte es inclusivo. Cada mes tiene su propia fecha de cierre.
CREATE VIEW cierres AS
WITH RECURSIVE meses(inicio) AS (
  SELECT '2026-01-01'
  UNION ALL SELECT date(inicio,'+1 month') FROM meses WHERE inicio < '2026-06-01'
)
SELECT inicio, date(inicio,'+1 month','-1 day') AS fin FROM meses;

-- Una fila por comprobante y cierre. Sumar los pagos antes de sumar los importes.
CREATE VIEW cartera AS
WITH aplicado AS (
  SELECT c.fin, p.documento, SUM(p.abono_clp) AS pagado
  FROM cierres c JOIN pagos p ON p.fecha_pago <= c.fin
  GROUP BY c.fin, p.documento
)
SELECT c.inicio, c.fin, d.documento, d.emision, d.importe_clp,
       COALESCE(a.pagado,0) AS abonado_clp,
       d.importe_clp-COALESCE(a.pagado,0) AS saldo_clp,
       CAST(julianday(c.fin)-julianday(d.emision) AS INTEGER) AS dias
FROM cierres c
JOIN documentos d ON d.emision <= c.fin AND d.situacion='emitido'
LEFT JOIN aplicado a ON a.fin=c.fin AND a.documento=d.documento;

-- La caja depende de la fecha del abono, no de la emisión.
CREATE VIEW resumen AS
WITH cajas AS (
  SELECT c.fin, SUM(p.abono_clp) AS caja,
         SUM(CASE WHEN d.emision < c.inicio THEN p.abono_clp ELSE 0 END) AS recuperado
  FROM cierres c JOIN pagos p ON p.fecha_pago BETWEEN c.inicio AND c.fin
  JOIN documentos d ON p.documento=d.documento AND d.situacion='emitido'
  GROUP BY c.fin
), saldos AS (
  SELECT fin,
    SUM(CASE WHEN emision >= inicio THEN importe_clp ELSE 0 END) AS emitido,
    SUM(CASE WHEN emision < inicio THEN saldo_clp ELSE 0 END) AS saldo_anterior,
    SUM(CASE WHEN abonado_clp>0 THEN saldo_clp ELSE 0 END) AS saldo_parcial,
    SUM(saldo_clp) AS saldo
  FROM cartera GROUP BY fin
)
SELECT s.fin, s.emitido, COALESCE(c.caja,0) AS caja, COALESCE(c.recuperado,0) AS recuperado,
       s.saldo, s.saldo_anterior, s.saldo_parcial
FROM saldos s LEFT JOIN cajas c USING(fin);
COMMIT;

-- 1. Seis cierres mensuales
SELECT * FROM resumen ORDER BY fin;
-- 2. Antigüedad desde la emisión. No se conoce el vencimiento contractual.
SELECT CASE WHEN dias<=30 THEN '01 | 0-30' WHEN dias<=60 THEN '02 | 31-60'
       WHEN dias<=90 THEN '03 | 61-90' ELSE '04 | 91+' END AS tramo,
       COUNT(*) AS documentos, SUM(saldo_clp) AS pendiente_clp
FROM cartera WHERE fin='2026-06-30' AND saldo_clp>0 GROUP BY tramo ORDER BY tramo;
-- 3. Controles. Una ejecución correcta devuelve cero filas en esta consulta.
WITH movimientos AS (
 SELECT *, LAG(saldo,1,0) OVER (ORDER BY fin) AS apertura FROM resumen
)
SELECT 'descuadre' AS problema, fin AS referencia FROM movimientos WHERE apertura+emitido-caja<>saldo
UNION ALL SELECT 'saldo negativo', documento FROM cartera WHERE saldo_clp<0
UNION ALL SELECT 'abono fuera de regla',p.pago FROM pagos p JOIN documentos d USING(documento)
WHERE p.fecha_pago<d.emision OR d.situacion<>'emitido';
