-- =============================================================
-- cafedata_clima_SIMULADO.sql -- PROVISÓRIO (apagar na Etapa 6)
-- Temperaturas INVENTADAS só para testar a consulta C4 com as
-- 15 vendas simuladas (todas em São Paulo). Não são dados reais.
-- Na Etapa 6 a tabela será preenchida pela API Open-Meteo.
-- =============================================================
DELETE FROM clima_diario;
INSERT INTO clima_diario (cidade, data_ref, temp_max, temp_min, precipitacao) VALUES
('São Paulo', '2026-01-02', 31.2, 20.1, 0.0),
('São Paulo', '2026-01-15', 28.4, 19.5, 2.3),
('São Paulo', '2026-01-20', 29.1, 19.8, 0.0),
('São Paulo', '2026-02-12', 27.0, 18.9, 8.6),
('São Paulo', '2026-03-03', 24.5, 17.2, 0.4),
('São Paulo', '2026-03-05', 26.8, 18.0, 0.0),
('São Paulo', '2026-03-06', 21.3, 16.4, 12.1),
('São Paulo', '2026-03-08', 30.4, 19.9, 0.0),
('São Paulo', '2026-03-09', 23.0, 17.5, 1.2);