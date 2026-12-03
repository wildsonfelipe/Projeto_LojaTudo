-- LOJATUDO | FASE 2 | 02 - CRIAR SCHEMAS STAGING E DW
-- Conectar previamente ao banco lojatudo_dw_v2.
DO $$
BEGIN
    IF current_database() <> 'lojatudo_dw_v2' THEN
        RAISE EXCEPTION 'Banco incorreto: %, esperado lojatudo_dw_v2', current_database();
    END IF;
END $$;

CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw;

-- Conferencia
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('staging','dw')
ORDER BY schema_name;
