CREATE TABLE Plano (
    id serial NOT NULL,
    tipo varchar(20) NOT NULL,
    ativo boolean NOT NULL DEFAULT true,
    dataInicio date NOT NULL,
    dataFim date NULL,
    formaPagamento varchar(50) NULL,
    exibirAnuncios boolean NOT NULL DEFAULT true,
    CONSTRAINT check_tipo CHECK (tipo IN ('GRATUITO', 'PRO')),
    CONSTRAINT Plano_pk PRIMARY KEY (id)
);

CREATE TABLE PlanoPRO (
    id int NOT NULL,
    permitirDelivery boolean NOT NULL DEFAULT true,
    CONSTRAINT PlanoPRO_pk PRIMARY KEY (id),
    CONSTRAINT fk_planopro_plano FOREIGN KEY (id) REFERENCES Plano (id) ON DELETE CASCADE
);

CREATE TABLE PlanoGratuito (
    id int NOT NULL,
    salvarLista boolean NOT NULL DEFAULT false,
    CONSTRAINT PlanoGratuito_pk PRIMARY KEY (id),
    CONSTRAINT fk_planogratuito_plano FOREIGN KEY (id) REFERENCES Plano (id) ON DELETE CASCADE
);

CREATE TABLE Usuario (
    id serial NOT NULL,
    nome varchar(100) NOT NULL,
    email varchar(100) NOT NULL,
    senha varchar(255) NOT NULL,
    cpf varchar(14) NOT NULL,
    dataNascimento date NULL,
    telefone varchar(20) NULL,
    ultimoAcesso timestamp NULL,
    id_plano int NULL,
    CONSTRAINT uq_email UNIQUE (email),
    CONSTRAINT uq_cpf UNIQUE (cpf),
    CONSTRAINT Usuario_pk PRIMARY KEY (id),
    CONSTRAINT fk_usuario_plano FOREIGN KEY (id_plano) REFERENCES Plano (id)
);

CREATE TABLE Dashboard (
    id serial NOT NULL,
    id_usuario int NOT NULL,
    CONSTRAINT uq_dashboard_usuario UNIQUE (id_usuario),
    CONSTRAINT Dashboard_pk PRIMARY KEY (id),
    CONSTRAINT fk_dashboard_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id) ON DELETE CASCADE
);

CREATE TABLE AnaliseCompras (
    id serial NOT NULL,
    id_usuario int NOT NULL,
    CONSTRAINT uq_analise_usuario UNIQUE (id_usuario),
    CONSTRAINT AnaliseCompras_pk PRIMARY KEY (id),
    CONSTRAINT fk_analise_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id) ON DELETE CASCADE
);

CREATE TABLE ListaDeCompras (
    id serial NOT NULL,
    nome varchar(100) NOT NULL,
    dataCriacao date NOT NULL DEFAULT current_date,
    id_usuario int NOT NULL,
    CONSTRAINT ListaDeCompras_pk PRIMARY KEY (id),
    CONSTRAINT fk_lista_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id) ON DELETE CASCADE
);

CREATE TABLE Produto (
    id serial NOT NULL,
    nome varchar(100) NOT NULL,
    preco numeric(10,2) NOT NULL,
    validade date NULL,
    unidade varchar(20) NULL,
    quantidadeMinima int NULL DEFAULT 1,
    CONSTRAINT Produto_pk PRIMARY KEY (id)
);

CREATE TABLE ItemLista (
    id serial NOT NULL,
    quantidade int NOT NULL DEFAULT 1,
    observacao varchar(255) NULL,
    id_lista int NOT NULL,
    id_produto int NOT NULL,
    CONSTRAINT ItemLista_pk PRIMARY KEY (id),
    CONSTRAINT fk_item_lista FOREIGN KEY (id_lista) REFERENCES ListaDeCompras (id) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES Produto (id)
);

CREATE TABLE Mercado (
    id serial NOT NULL,
    nome varchar(100) NOT NULL,
    endereco varchar(255) NOT NULL,
    CONSTRAINT Mercado_pk PRIMARY KEY (id)
);

CREATE TABLE Estoque (
    id serial NOT NULL,
    localizacao varchar(100) NULL,
    id_mercado int NOT NULL,
    CONSTRAINT Estoque_pk PRIMARY KEY (id),
    CONSTRAINT fk_estoque_mercado FOREIGN KEY (id_mercado) REFERENCES Mercado (id) ON DELETE CASCADE
);

CREATE TABLE EstoqueProduto (
    id_estoque int NOT NULL,
    id_produto int NOT NULL,
    CONSTRAINT EstoqueProduto_pk PRIMARY KEY (id_estoque, id_produto),
    CONSTRAINT fk_ep_estoque FOREIGN KEY (id_estoque) REFERENCES Estoque (id) ON DELETE CASCADE,
    CONSTRAINT fk_ep_produto FOREIGN KEY (id_produto) REFERENCES Produto (id) ON DELETE CASCADE
);

CREATE TABLE MercadosProximos (
    id serial NOT NULL,
    localizacaoUsuario varchar(255) NOT NULL,
    raioBusca numeric(8,2) NOT NULL,
    id_usuario int NOT NULL,
    id_mercado int NULL,
    CONSTRAINT MercadosProximos_pk PRIMARY KEY (id),
    CONSTRAINT fk_mp_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id) ON DELETE CASCADE,
    CONSTRAINT fk_mp_mercado FOREIGN KEY (id_mercado) REFERENCES Mercado (id)
);

CREATE TABLE Favorito (
    id serial NOT NULL,
    dataAdicao date NOT NULL DEFAULT current_date,
    id_usuario int NOT NULL,
    id_lista int NOT NULL,
    CONSTRAINT Favorito_pk PRIMARY KEY (id),
    CONSTRAINT fk_fav_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id) ON DELETE CASCADE,
    CONSTRAINT fk_fav_lista FOREIGN KEY (id_lista) REFERENCES ListaDeCompras (id) ON DELETE CASCADE
);

CREATE TABLE PedidoDelivery (
    id serial NOT NULL,
    dataPedido timestamp NOT NULL DEFAULT current_timestamp,
    status varchar(30) NOT NULL DEFAULT 'PENDENTE',
    valorTotal numeric(10,2) NOT NULL,
    id_usuario int NOT NULL,
    id_mercado int NOT NULL,
    CONSTRAINT check_status CHECK (status IN ('PENDENTE', 'CONFIRMADO', 'EM_ENTREGA', 'ENTREGUE', 'CANCELADO')),
    CONSTRAINT PedidoDelivery_pk PRIMARY KEY (id),
    CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id),
    CONSTRAINT fk_pedido_mercado FOREIGN KEY (id_mercado) REFERENCES Mercado (id)
);


INSERT INTO Plano (tipo, ativo, dataInicio, dataFim, formaPagamento, exibirAnuncios)
VALUES
    ('GRATUITO', true, '2024-01-01', null,         null,     true),
    ('PRO',      true, '2024-03-15', '2025-03-15', 'CARTAO', false);

INSERT INTO PlanoPRO (id, permitirDelivery) VALUES (2, true);
INSERT INTO PlanoGratuito (id, salvarLista) VALUES (1, false);

INSERT INTO Usuario (nome, email, senha, cpf, dataNascimento, telefone, ultimoAcesso, id_plano)
VALUES
    ('Ana Lima',    'ana@email.com',   'hash_ana',   '111.111.111-11', '1995-04-20', '31911110001', now(), 1),
    ('Bruno Silva', 'bruno@email.com', 'hash_bruno', '222.222.222-22', '1990-08-15', '31922220002', now(), 2);

INSERT INTO Dashboard (id_usuario) VALUES (1), (2);
INSERT INTO AnaliseCompras (id_usuario) VALUES (1), (2);

INSERT INTO Mercado (nome, endereco)
VALUES
    ('Supermercado BH',  'Av. Afonso Pena, 1000 - BH'),
    ('Atacadao Norte',   'Rua das Flores, 500 - BH');

INSERT INTO Estoque (localizacao, id_mercado)
VALUES
    ('Corredor A', 1),
    ('Corredor B', 2);

INSERT INTO Produto (nome, preco, validade, unidade, quantidadeMinima)
VALUES
    ('Arroz 5kg',   18.90, '2025-12-31', 'pacote', 1),
    ('Feijao 1kg',   8.50, '2025-10-31', 'pacote', 1),
    ('Leite Integral', 4.99, '2025-03-01', 'litro', 2);

INSERT INTO EstoqueProduto (id_estoque, id_produto)
VALUES
    (1, 1),
    (1, 2),
    (2, 3);

INSERT INTO ListaDeCompras (nome, dataCriacao, id_usuario)
VALUES
    ('Compras da Semana',   '2024-11-01', 1),
    ('Churrasco de Sabado', '2024-11-05', 2);

INSERT INTO ItemLista (quantidade, observacao, id_lista, id_produto)
VALUES
    (2, 'Marca preferida', 1, 1),
    (1, null,              1, 2),
    (3, 'Integral',        2, 3);

INSERT INTO Favorito (dataAdicao, id_usuario, id_lista)
VALUES
    ('2024-11-02', 1, 1);

INSERT INTO MercadosProximos (localizacaoUsuario, raioBusca, id_usuario, id_mercado)
VALUES
    ('Rua A, 100 - BH', 5.0,  1, 1),
    ('Rua B, 200 - BH', 10.0, 2, 2);

INSERT INTO PedidoDelivery (dataPedido, status, valorTotal, id_usuario, id_mercado)
VALUES
    ('2024-11-10 14:00:00', 'ENTREGUE', 95.40, 2, 1),
    ('2024-12-01 09:00:00', 'PENDENTE', 67.80, 1, 2);


SELECT u.id, u.nome, u.email, p.tipo AS plano
FROM Usuario u
JOIN Plano p ON u.id_plano = p.id;

SELECT il.id, pr.nome AS produto, il.quantidade, il.observacao
FROM ItemLista il
JOIN Produto pr ON il.id_produto = pr.id
WHERE il.id_lista = 1;

SELECT pd.id, u.nome AS usuario, m.nome AS mercado, pd.valorTotal, pd.status
FROM PedidoDelivery pd
JOIN Usuario u ON pd.id_usuario = u.id
JOIN Mercado m ON pd.id_mercado = m.id
WHERE pd.status = 'PENDENTE';

SELECT p.nome, p.preco, p.unidade, e.localizacao
FROM EstoqueProduto ep
JOIN Produto p ON ep.id_produto = p.id
JOIN Estoque e ON ep.id_estoque = e.id
WHERE e.id_mercado = 1;

SELECT lc.nome AS lista, f.dataAdicao
FROM Favorito f
JOIN ListaDeCompras lc ON f.id_lista = lc.id
WHERE f.id_usuario = 1;


UPDATE Produto SET preco = 20.50 WHERE id = 1;

UPDATE ItemLista SET quantidade = 5 WHERE id = 1;

UPDATE PedidoDelivery SET status = 'EM_ENTREGA' WHERE id = 2;

UPDATE Usuario SET ultimoAcesso = now() WHERE id = 1;


DELETE FROM ItemLista WHERE id = 3;

DELETE FROM ListaDeCompras WHERE id = 2;

DELETE FROM Favorito WHERE id = 1;

DELETE FROM PedidoDelivery WHERE status = 'CANCELADO';
