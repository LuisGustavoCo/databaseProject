-- 1. Seleção Simples: Listar todos os veículos disponíveis para aluguel.
SELECT placa, modelo, marca FROM VEICULO WHERE status = 'Disponível';

-- 2. Junção (INNER JOIN): Detalhes do contrato mostrando nome do cliente, placa do veículo e data de retirada
SELECT c.nome, v.placa, ca.data_retirada 
FROM CONTRATO_ALUGUEL ca
INNER JOIN CLIENTE c ON ca.id_cliente = c.id_cliente
INNER JOIN VEICULO v ON ca.id_veiculo = v.id_veiculo;

-- 3. Junção (LEFT JOIN): Listar todos os clientes e seus contratos, incluindo clientes que ainda não alugaram (caso de borda).
SELECT c.nome, ca.id_contrato 
FROM CLIENTE c
LEFT JOIN CONTRATO_ALUGUEL ca ON c.id_cliente = ca.id_cliente;

-- 4. Junção (RIGHT JOIN): Garante que todas filiais apareçam mesmo que não hajam contratos com origem nela.
SELECT ca.id_contrato, f.nome_filial 
FROM CONTRATO_ALUGUEL ca
RIGHT JOIN FILIAL f ON ca.id_filial_origem = f.id_filial;

-- 5. Função de Agregação (GROUP BY): Quantidade de contratos emitidos por cada filial de origem.
SELECT f.nome_filial, COUNT(ca.id_contrato) AS total_contratos
FROM FILIAL f
INNER JOIN CONTRATO_ALUGUEL ca ON f.id_filial = ca.id_filial_origem
GROUP BY f.nome_filial;

-- 6. Função de Agregação (HAVING): Filiais de destino que receberam mais de 5 devoluções previstas.
SELECT f.nome_filial, COUNT(ca.id_contrato) AS devolucoes_recebidas
FROM FILIAL f
INNER JOIN CONTRATO_ALUGUEL ca ON f.id_filial = ca.id_filial_destino
GROUP BY f.nome_filial
HAVING COUNT(ca.id_contrato) > 5;

-- 7. Subconsulta Não-Correlacionada: Buscar contratos cujo valor da diária é maior que a média de diárias de todos os contratos.
SELECT id_contrato, valor_diaria 
FROM CONTRATO_ALUGUEL 
WHERE valor_diaria > (SELECT AVG(valor_diaria) FROM CONTRATO_ALUGUEL);

-- 8. Subconsulta Correlacionada: Encontrar clientes que possuem mais de um número de telefone cadastrado.
SELECT nome FROM CLIENTE c
WHERE (SELECT COUNT(*) FROM CLIENTE_TELEFONE ct WHERE ct.id_cliente = c.id_cliente) > 1;

-- 9. Operador de Conjunto (UNION): Uma lista unificada de todas as cidades onde a empresa tem operações (Filiais) ou onde residem clientes.
SELECT cidade AS localidade FROM FILIAL
UNION
SELECT cidade AS localidade FROM CLIENTE; 

-- 10. View de Faturamento: Uma view para consolidar a receita total por contrato.
CREATE VIEW vw_faturamento_contratos AS
SELECT ca.id_contrato, c.nome AS cliente, SUM(p.valor_pago) AS total_pago
FROM CONTRATO_ALUGUEL ca
INNER JOIN CLIENTE c ON ca.id_cliente = c.id_cliente
INNER JOIN PAGAMENTO p ON ca.id_contrato = p.id_contrato
GROUP BY ca.id_contrato, c.nome;

-- Consulta usando a View: Listar apenas os contratos que já pagaram mais de R$ 1000.
SELECT * FROM vw_faturamento_contratos WHERE Total_Pago > 1000.00;