CREATE TABLE FILIAL (
    id_filial SERIAL PRIMARY KEY,
    nome_filial VARCHAR(100) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    endereco TEXT NOT NULL,
    telefone VARCHAR(20)
); 

CREATE TABLE CLIENTE (
    id_cliente SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL, -- RI1
    rua VARCHAR(100) NOT NULL,
    numero VARCHAR(10),
    bairro VARCHAR(50),
    cidade VARCHAR(100) NOT NULL,
    cep VARCHAR(10) NOT NULL,
    numero_cnh VARCHAR(20) NOT NULL,
    validade_cnh DATE NOT NULL
);


CREATE TABLE VEICULO (
    id_veiculo SERIAL PRIMARY KEY,
    placa VARCHAR(10) UNIQUE NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    ano INT CHECK (Ano >= 2010),
    status VARCHAR(20) DEFAULT 'Disponível' CHECK (Status IN ('Disponível', 'Alugado', 'Manutenção')),
    tipo_veiculo VARCHAR(20) CHECK (Tipo_Veiculo IN ('Passeio', 'Utilitario')) NOT NULL
);

CREATE TABLE CLIENTE_TELEFONE (
    id_telefone SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    FOREIGN KEY (ID_Cliente) REFERENCES CLIENTE(ID_Cliente) ON DELETE CASCADE
);

CREATE TABLE CARRO_PASSEIO (
    id_veiculo INT PRIMARY KEY,
    numero_portas INT CHECK (Numero_Portas IN (2, 4)),
    possui_ar BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (ID_Veiculo) REFERENCES VEICULO(ID_Veiculo) ON DELETE CASCADE
);

CREATE TABLE UTILITARIO (
    id_veiculo INT PRIMARY KEY,
    capacidade_carga_kg DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (ID_Veiculo) REFERENCES VEICULO(ID_Veiculo) ON DELETE CASCADE
);

CREATE TABLE CONTRATO_ALUGUEL (
    id_contrato SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_veiculo INT NOT NULL,
    id_filial_origem INT NOT NULL,
    id_filial_destino INT NOT NULL,
    data_retirada DATE NOT NULL,
    data_prevista_devolucao DATE NOT NULL,
    valor_diaria DECIMAL(10, 2) NOT NULL,
    CONSTRAINT chk_datas CHECK (data_prevista_devolucao >= data_retirada), 
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente),
    FOREIGN KEY (id_veiculo) REFERENCES VEICULO(id_veiculo),
    FOREIGN KEY (id_filial_origem) REFERENCES FILIAL(id_filial),
    FOREIGN KEY (id_filial_destino) REFERENCES FILIAL(id_filial)
);

CREATE TABLE DEVOLUCAO (
    id_devolucao SERIAL PRIMARY KEY,
    id_contrato INT UNIQUE NOT NULL, 
    data_entrega_real DATE NOT NULL,
    quilometragem_fim INT NOT NULL,
    observacoes TEXT,
    status VARCHAR(50),
    FOREIGN KEY (id_contrato) REFERENCES CONTRATO_ALUGUEL(id_contrato)
);

CREATE TABLE PAGAMENTO (
    id_pagamento SERIAL PRIMARY KEY,
    id_contrato INT NOT NULL,
    data_pagamento DATE NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL,
    forma_pagamento VARCHAR(30) CHECK (Forma_Pagamento IN ('Cartão', 'Pix', 'Dinheiro')),
    descricao TEXT,
    FOREIGN KEY (id_contrato) REFERENCES CONTRATO_ALUGUEL(id_contrato)
);