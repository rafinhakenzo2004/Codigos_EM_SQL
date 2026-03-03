-- a) Dado um número inteiro. Calcule e mostre o seu fatorial. (Não usar entrada superior a 12)

DECLARE @Numero INT = 5; -- Altere aqui para o número desejado (máx. 12)

IF @Numero < 0 OR @Numero > 12
BEGIN
    PRINT 'Por favor, insira um número entre 0 e 12.';
END
ELSE
BEGIN
    WITH FatorialCTE AS (
        SELECT 
            1 AS Iteracao, 
            1 AS Resultado
        
        UNION ALL
        
        SELECT 
            Iteracao + 1, 
            Resultado * (Iteracao + 1)
        FROM FatorialCTE
        WHERE Iteracao < @Numero
    )
    SELECT 
        @Numero AS NumeroOriginal,
        Resultado AS Fatorial
    FROM FatorialCTE
    WHERE Iteracao = @Numero;
END

DECLARE @A FLOAT = 1;
DECLARE @B FLOAT = -5;
DECLARE @C FLOAT = 6;

DECLARE @Delta FLOAT;
DECLARE @X1 FLOAT;
DECLARE @X2 FLOAT;

-- b) Dados A, B, e C de uma equação do 2o grau da fórmula AX2+BX+C=0. Verifique e mostre a
-- existência de raízes reais e se caso exista, calcule e mostre. Caso não existam, exibir mensagem.

-- 1. Cálculo do Delta: B² - 4AC
SET @Delta = POWER(@B, 2) - (4 * @A * @C);

PRINT 'Equação: (' + CAST(@A AS VARCHAR) + ')x² + (' + CAST(@B AS VARCHAR) + ')x + (' + CAST(@C AS VARCHAR) + ') = 0';
PRINT 'Delta: ' + CAST(@Delta AS VARCHAR);
PRINT '-----------------------------------------';

-- 2. Verificação de existência de raízes
IF @A = 0
BEGIN
    PRINT 'Erro: "A" não pode ser zero em uma equação do 2º grau.';
END
ELSE IF @Delta < 0
BEGIN
    PRINT 'Resultado: Não existem raízes reais (Delta negativo).';
END
ELSE
BEGIN
    -- 3. Cálculo das raízes
    SET @X1 = (-@B + SQRT(@Delta)) / (2 * @A);
    SET @X2 = (-@B - SQRT(@Delta)) / (2 * @A);

    IF @Delta = 0
    BEGIN
        PRINT 'Resultado: Existe uma única raiz real:';
        PRINT 'X = ' + CAST(@X1 AS VARCHAR);
    END
    ELSE
    BEGIN
        PRINT 'Resultado: Existem duas raízes reais:';
        PRINT 'X1 = ' + CAST(@X1 AS VARCHAR);
        PRINT 'X2 = ' + CAST(@X2 AS VARCHAR);
    END
END

-- c) Calcule e mostre quantos anos serão necessários para que Ana seja maior que Maria sabendo
-- que Ana tem 1,10 m e cresce 3 cm ao ano e Maria tem 1,5 m e cresce 2 cm ao ano.

DECLARE @AlturaAna FLOAT = 1.10;
DECLARE @CrescimentoAna FLOAT = 0.03;

DECLARE @AlturaMaria FLOAT = 1.50;
DECLARE @CrescimentoMaria FLOAT = 0.02;

WITH EvolucaoAnual AS (
    SELECT 
        0 AS Anos, 
        @AlturaAna AS AlturaAna, 
        @AlturaMaria AS AlturaMaria
    
    UNION ALL

SELECT 
        Anos + 1, 
        AlturaAna + @CrescimentoAna, 
        AlturaMaria + @CrescimentoMaria
    FROM EvolucaoAnual
    WHERE AlturaAna <= AlturaMaria 
)

SELECT TOP 1
	Anos AS 'Anos Necessarios',
	ROUND(AlturaAna, 2) AS 'Altura Final Ana(m)',
	ROUND(AlturaMaria, 2) AS 'Altura Final Maria(m)'
FROM EvolucaoAnual
ORDER BY Anos DESC;

-- d) Seja a seguinte série: 1, 4, 4, 2, 5, 5, 3, 6, 6, 4, 7, 7, ...
-- Escreva uma aplicação que a escreva N termos

DECLARE @N INT = 15; 

WITH Base AS (
    SELECT 1 AS Trio
    UNION ALL
    SELECT Trio + 1
    FROM Base
    WHERE Trio < (@N / 3.0)
),
TermosExpandidos AS (
    SELECT 
        Trio,
        V.Valor,
        ROW_NUMBER() OVER (ORDER BY Trio, V.Ordem) AS Posicao
    FROM Base
    CROSS APPLY (
        SELECT Trio AS Valor, 1 AS Ordem
        UNION ALL
        SELECT Trio + 3, 2
        UNION ALL
        SELECT Trio + 3, 3
    ) V
)

SELECT Valor
FROM TermosExpandidos
WHERE Posicao <= @N
ORDER BY Posicao;

--e) Considerando a tabela abaixo, gere uma database, a tabela e crie um algoritmo para inserir
-- uma massa de dados, com 50 registros, para fins de teste, com as regras estabelecidas (Não
-- usar constraints na criação da tabela)
-- Produto:
-- Codigo INT (PK) / Nome VARCHAR(30) / Valor DECIMAL(7,2) / Vencimento DATE

-- • Código inicia em 50001 e incrementa de 1 em 1
-- • Nome segue padrão simples: Produto 1, Produto 2, Produto 3, etc.
-- • Valor, gerar um número aleatório* entre 10.00 e 100.00
-- • Vencimento, gerar um número aleatório* entre 3 e 7 e, usando a função específica para
-- soma de datas no SQL Server, somar o valor gerado à data de hoje.

-- * Função RAND() gera números aleatórios entre 0 e 0,9999...

CREATE DATABASE GestaoProduto;
GO

USE GestaoProduto;
GO

CREATE TABLE Produto (
	Codigo INT,
	Nome VARCHAR(30),
	Valor DECIMAL(7, 2),
	Vencimento DATE
);

DECLARE @Contador INT = 1;
DECLARE @TotalRegistro INT =50;
DECLARE @CodigoInicial INT = 50001;

WHILE @Contador <= @TotalRegistro 
	BEGIN
		INSERT INTO Produto (Codigo, Nome, Valor, Vencimento)
		VALUES (
			@CodigoInicial,
			'Produto ' + CAST(@Contador AS VARCHAR),
			ROUND((RAND() * (100.00 - 10.00)) + 10.00, 2),
			DATEADD(DAY, FLOOR(RAND() * (8 - 3) + 3), GETDATE())
		);
	SET @CodigoInicial = @CodigoInicial + 1;
	SET @Contador = @Contador + 1;
END

SELECT * FROM Produto;

-- f) Considerando a tabela abaixo, gere uma database, a tabela e crie um algoritmo para inserir
-- uma massa de dados, com 50 registros, para fins de teste, com as regras estabelecidas (Não
-- usar constraints na criação da tabela)

-- Livro
-- ID INT (PK) / Título VARCHAR(30) / Qtd_Páginas INT / Qtd_Estoque INT

-- • Código inicia em 981101 e incrementa de 1 em 1
-- • Título segue padrão simples: Livro 981101, Livro 981102, Livro 981103, etc.
-- • Qtd_paginas deve ser um número aleatório entre 100 e 400
-- • Qtd_Estoque deve ser um número aleatório entre 2 e 20

CREATE DATABASE GestaoLivro;
GO

USE GestaoLivro;
GO

CREATE TABLE Livro (
	ID INT,
	Titulo VARCHAR(30),
	Qtd_Paginas INT,
	Qtd_Estoque INT
)

DECLARE @Contador INT = 1;
DECLARE @TotalRegistro INT = 50;
DECLARE @InicioCodigo INT = 981101;

WHILE @Contador <= @TotalRegistro
	BEGIN 
		INSERT INTO Livro (ID, Titulo, Qtd_Paginas, Qtd_Estoque)
		VALUES (
			@InicioCodigo,
			'Livro ' + CAST(@InicioCodigo AS VARCHAR),
			ROUND((RAND() * (400.00 - 100.0 + 1)) + 100.0, 2),
			ROUND((RAND() * (20.0 - 2.0 + 1)) + 2.0, 2)
		)
	SET @InicioCodigo = @InicioCodigo + 1;
	SET @Contador = @Contador + 1;
END

SELECT * FROM Livro;