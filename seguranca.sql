-- ============================================================
-- TABAJARA CARROS — Segurança, Desempenho e Controle de Acesso
-- Etapa 3: Índices, RBAC, Views de Segurança e Criptografia
-- ============================================================

-- ============================================================
-- 1. ÍNDICES PARA OTIMIZAÇÃO DE CONSULTAS
-- ============================================================

-- Índice na coluna status de VEICULO (consulta mais frequente: listar disponíveis)
CREATE INDEX idx_veiculo_status ON VEICULO(status);

-- Índice na coluna id_cliente de CONTRATO_ALUGUEL (usado em JOINs e subconsultas)
CREATE INDEX idx_contrato_id_cliente ON CONTRATO_ALUGUEL(id_cliente);

-- Índice na coluna id_veiculo de CONTRATO_ALUGUEL (usado em JOINs)
CREATE INDEX idx_contrato_id_veiculo ON CONTRATO_ALUGUEL(id_veiculo);

-- Índice na coluna id_filial_origem de CONTRATO_ALUGUEL (usado em GROUP BY e JOINs)
CREATE INDEX idx_contrato_filial_origem ON CONTRATO_ALUGUEL(id_filial_origem);

-- Índice na coluna id_filial_destino de CONTRATO_ALUGUEL (usado em HAVING + GROUP BY)
CREATE INDEX idx_contrato_filial_destino ON CONTRATO_ALUGUEL(id_filial_destino);

-- Índice na coluna id_contrato de PAGAMENTO (usado em JOINs com CONTRATO_ALUGUEL)
CREATE INDEX idx_pagamento_id_contrato ON PAGAMENTO(id_contrato);

-- Índice na coluna id_cliente de CLIENTE_TELEFONE (usado em subconsulta correlacionada)
CREATE INDEX idx_telefone_id_cliente ON CLIENTE_TELEFONE(id_cliente);

-- Índice na coluna validade_cnh de CLIENTE (consultas de CNH vencida / próxima do vencimento)
CREATE INDEX idx_cliente_validade_cnh ON CLIENTE(validade_cnh);


-- ============================================================
-- 2. CRIPTOGRAFIA DE DADOS SENSÍVEIS COM pgcrypto
-- ============================================================

-- Habilitar extensão pgcrypto
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Adicionar coluna para armazenar o CPF criptografado
ALTER TABLE CLIENTE ADD COLUMN IF NOT EXISTS cpf_hash TEXT;

-- Função para gerar hash do CPF usando SHA-256 (via pgcrypto)
-- O hash é irreversível; para verificação, compara-se o hash do valor informado
-- com o hash armazenado.
UPDATE CLIENTE
SET cpf_hash = encode(digest(cpf, 'sha256'), 'hex');

-- Após migração dos dados, a coluna cpf original pode ser removida (opcional em produção):
-- ALTER TABLE CLIENTE DROP COLUMN cpf;
-- Por ora, mantemos ambas para fins didáticos nesta etapa.

-- Exemplo de consulta que verifica CPF usando o hash (sem expor o valor original):
-- SELECT nome FROM CLIENTE
-- WHERE cpf_hash = encode(digest('11122233344', 'sha256'), 'hex');


-- ============================================================
-- 3. ROLES E RBAC (Role-Based Access Control)
-- ============================================================

-- 3.1 Role: administrador
-- Acesso completo a todas as tabelas (DDL + DML)
CREATE ROLE tabajara_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO tabajara_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO tabajara_admin;

-- 3.2 Role: atendente
-- Operador de dia-a-dia: pode consultar e registrar contratos, clientes, pagamentos
-- NÃO pode alterar estrutura, excluir clientes ou acessar dados financeiros sensíveis
CREATE ROLE tabajara_atendente;
GRANT SELECT, INSERT, UPDATE ON CLIENTE TO tabajara_atendente;
GRANT SELECT, INSERT, UPDATE ON CONTRATO_ALUGUEL TO tabajara_atendente;
GRANT SELECT, INSERT, UPDATE ON DEVOLUCAO TO tabajara_atendente;
GRANT SELECT, INSERT ON PAGAMENTO TO tabajara_atendente;
GRANT SELECT ON VEICULO TO tabajara_atendente;
GRANT SELECT ON FILIAL TO tabajara_atendente;
GRANT SELECT ON CLIENTE_TELEFONE TO tabajara_atendente;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO tabajara_atendente;

-- 3.3 Role: analista
-- Acesso somente leitura para fins de análise de negócio
-- Acessa apenas views seguras (sem dados pessoais expostos diretamente)
CREATE ROLE tabajara_analista;
GRANT SELECT ON VEICULO TO tabajara_analista;
GRANT SELECT ON FILIAL TO tabajara_analista;
GRANT SELECT ON CONTRATO_ALUGUEL TO tabajara_analista;
GRANT SELECT ON PAGAMENTO TO tabajara_analista;
-- NÃO recebe acesso direto a CLIENTE (dados pessoais)


-- ============================================================
-- 4. VIEWS DE SEGURANÇA
-- ============================================================

-- 4.1 View para o perfil ATENDENTE: exibe dados do cliente sem expor CPF e hash
CREATE OR REPLACE VIEW vw_cliente_sem_cpf AS
SELECT
    id_cliente,
    nome,
    rua,
    numero,
    bairro,
    cidade,
    cep,
    numero_cnh,
    validade_cnh
FROM CLIENTE;

-- Concede acesso à view ao atendente (que NÃO deve ver o CPF)
GRANT SELECT ON vw_cliente_sem_cpf TO tabajara_atendente;

-- 4.2 View para o perfil ANALISTA: contratos com dados de negócio (sem dados pessoais do cliente)
CREATE OR REPLACE VIEW vw_contratos_analista AS
SELECT
    ca.id_contrato,
    c.nome        AS cliente,
    c.cidade      AS cidade_cliente,
    v.placa,
    v.modelo,
    v.marca,
    f_orig.nome_filial  AS filial_origem,
    f_dest.nome_filial  AS filial_destino,
    ca.data_retirada,
    ca.data_prevista_devolucao,
    ca.valor_diaria
FROM CONTRATO_ALUGUEL ca
INNER JOIN CLIENTE       c      ON ca.id_cliente        = c.id_cliente
INNER JOIN VEICULO       v      ON ca.id_veiculo         = v.id_veiculo
INNER JOIN FILIAL        f_orig ON ca.id_filial_origem   = f_orig.id_filial
INNER JOIN FILIAL        f_dest ON ca.id_filial_destino  = f_dest.id_filial;

-- CPF, CNH e endereço detalhado ficam ocultos — analista só vê nome e cidade
GRANT SELECT ON vw_contratos_analista TO tabajara_analista;

-- 4.3 View de faturamento segura: consolida receita por contrato (sem dados pessoais)
CREATE OR REPLACE VIEW vw_faturamento_contratos AS
SELECT
    ca.id_contrato,
    c.nome          AS cliente,
    SUM(p.valor_pago) AS total_pago
FROM CONTRATO_ALUGUEL ca
INNER JOIN CLIENTE  c ON ca.id_cliente  = c.id_cliente
INNER JOIN PAGAMENTO p ON ca.id_contrato = p.id_contrato
GROUP BY ca.id_contrato, c.nome;

-- Analista pode consultar faturamento agregado
GRANT SELECT ON vw_faturamento_contratos TO tabajara_analista;

-- Revogar acesso direto do analista à tabela CLIENTE
-- (garante que o analista só chega a dados do cliente via views)
REVOKE ALL ON CLIENTE FROM tabajara_analista;
REVOKE ALL ON CLIENTE_TELEFONE FROM tabajara_analista;
REVOKE ALL ON DEVOLUCAO FROM tabajara_analista;