INSERT INTO FILIAL (nome_filial, cidade, endereco, telefone) VALUES
('Matriz', 'Maceió', 'Av. Sandoval Arroxelas, 100, Ponta Verde', '8298017677'),
('Filial Agreste', 'Arapiraca', 'Rodovia AL-220, Km 5', '8298007587'),
('Filial Aeroporto Zumbi', 'Rio Largo', 'Aeroporto Internacional, Portão B', '8292017177'),
('Filial Sertão', 'Delmiro Gouveia', 'Rua Floriano Peixoto, 120, Centro', '8293017633'),
('Filial Norte', 'Maragogi', 'Rodovia AL-101 Norte, Km 130', '8298007633');


INSERT INTO CLIENTE (nome, cpf, rua, numero, bairro, cidade, cep, numero_cnh, validade_cnh) VALUES
('Josué Messias', '11122233344', 'Rua Augusta', '10', 'Centro', 'Maceió', '57000000', '12345678901', '2028-05-10'),
('Luís Gustavo Correia', '55566677788', 'Av. Barbara', '200', 'Alto do Cruzeiro', 'Arapiraca', '57312000', '98765432109', '2027-12-15'),
('Ana Clara Souza', '99988877766', 'Rua Castelo Branco', '35', 'Ponta Verde', 'Maceió', '57035000', '11223344556', '2025-10-20'),
('Carlos Eduardo Lima', '44433322211', 'Rua Dutra', '1024', 'Jatiúca', 'Maceió', '57036000', '66554433221', '2029-01-05'),
('Mariana Alves', '77711122233', 'Rua Eustaquio', '50', 'Centro', 'Maragogi', '57955000', '99887766554', '2026-08-30'),
('Cliente Fantasma', '00000000000', 'Rua Folhinha', '0', 'Nenhum', 'Rio Largo', '57100000', '00000000000', '2030-12-31');

INSERT INTO CLIENTE_TELEFONE (id_cliente, telefone) VALUES
(1, '82999991111'),
(1, '82988881111'), 
(2, '82999992222'),
(3, '82999993333'),
(4, '82999994444'),
(5, '82999995555');

INSERT INTO VEICULO (placa, modelo, marca, ano, status, tipo_veiculo) VALUES
('ABC1234', 'Onix', 'Chevrolet', 2022, 'Disponível', 'Passeio'),
('XYZ9876', 'Strada', 'Fiat', 2023, 'Alugado', 'Utilitario'),
('QWE5555', 'Corolla', 'Toyota', 2021, 'Disponível', 'Passeio'),
('RTY4444', 'Hilux', 'Toyota', 2020, 'Manutenção', 'Utilitario'),
('Uio3333', 'HB20', 'Hyundai', 2023, 'Alugado', 'Passeio'),
('PAS1111', 'Mobi', 'Fiat', 2024, 'Disponível', 'Passeio');

INSERT INTO CARRO_PASSEIO (id_veiculo, numero_portas, possui_ar) VALUES
(1, 4, TRUE),
(3, 4, TRUE),
(5, 4, TRUE),
(6, 4, FALSE);

INSERT INTO UTILITARIO (id_veiculo, capacidade_carga_kg) VALUES
(2, 720.00),
(4, 1000.00);

INSERT INTO CONTRATO_ALUGUEL (id_cliente, id_veiculo, id_filial_origem, id_filial_destino, data_retirada, data_prevista_devolucao, valor_diaria) VALUES
(1, 1, 1, 2, '2026-05-01', '2026-05-05', 150.00),
(2, 2, 2, 2, '2026-05-02', '2026-05-10', 250.00),
(3, 3, 3, 2, '2026-05-05', '2026-05-07', 180.00),
(4, 5, 1, 2, '2026-05-10', '2026-05-15', 160.00),
(5, 4, 4, 2, '2026-05-12', '2026-05-14', 350.00), 
(1, 6, 5, 2, '2026-05-15', '2026-05-20', 120.00),
(2, 1, 2, 1, '2026-05-20', '2026-05-25', 150.00),
(3, 2, 1, 1, '2026-05-22', '2026-05-24', 250.00),
(4, 5, 2, 2, '2026-05-25', '2026-05-30', 160.00),
(5, 2, 1, 3, '2026-05-28', '2026-06-05', 250.00);

INSERT INTO DEVOLUCAO (id_contrato, data_entrega_real, quilometragem_fim, observacoes, status) VALUES
(1, '2026-05-05', 10500, 'Tudo ok', 'Concluído'),
(2, '2026-05-10', 5200, 'Pequeno arranhão', 'Concluído'),
(3, '2026-05-07', 15300, 'Tudo ok', 'Concluído'),
(4, '2026-05-15', 8400, 'Tudo ok', 'Concluído'),
(5, '2026-05-14', 20100, 'Tudo ok', 'Concluído'),
(6, '2026-05-20', 1200, 'Tudo ok', 'Concluído'),
(7, '2026-05-25', 10800, 'Atraso de 1 hora', 'Concluído'),
(8, '2026-05-24', 5600, 'Tudo ok', 'Concluído');

INSERT INTO PAGAMENTO (id_contrato, data_pagamento, valor_pago, forma_pagamento, descricao) VALUES
(1, '2026-05-05', 600.00, 'Cartão', '4 diárias'),
(2, '2026-05-10', 2000.00, 'Pix', '8 diárias'), 
(3, '2026-05-07', 360.00, 'Cartão', '2 diárias'),
(4, '2026-05-15', 800.00, 'Dinheiro', '5 diárias'),
(5, '2026-05-14', 700.00, 'Pix', '2 diárias'),
(6, '2026-05-20', 600.00, 'Cartão', '5 diárias'),
(7, '2026-05-25', 750.00, 'Pix', '5 diárias'),
(8, '2026-05-24', 500.00, 'Cartão', '2 diárias'),
(9, '2026-05-25', 160.00, 'Dinheiro', 'Sinal de reserva'),
(10, '2026-05-28', 500.00, 'Cartão', 'Sinal de reserva');

INSERT INTO CLIENTE (nome, cpf, rua, numero, bairro, cidade, cep, numero_cnh, validade_cnh) VALUES
('Ricardo Kosky', '777020233', 'Rua Laercio', '20', 'Cordovil', 'Feira Grande', '57915000', '99547766554', '2026-07-30')