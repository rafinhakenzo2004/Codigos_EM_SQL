-- a) Fazer um algoritmo que leia 1 número e mostre se são múltiplos de 2,3,5 ou nenhum deles

DECLARE @Numero INT = 15;

IF  (@Numero % 2 = 0 OR @Numero % 3 = 0 OR @Numero % 5 = 0)
BEGIN
	PRINT 'O número ' + CAST(@Numero AS VARCHAR) + ' é multiplo de: ' 
	IF (@Numero % 2 = 0) PRINT ' 2 '
	IF (@Numero % 3 = 0) PRINT ' 3 '
	IF (@Numero % 5 = 0) PRINT ' 5 '
END
ELSE 
BEGIN
	PRINT 'Esse número nao é multiplo de 2, 3 ou 5'
END

-- b) Fazer um algoritmo que leia 3 números e mostre o maior e o menor

DECLARE @N1 INT = 25;
DECLARE @N2 INT = 32;
DECLARE @N3 INT = 52;

DECLARE @Maior INT;
DECLARE @Menor INT;

SET @Maior = @N1;

IF @N2 > @Maior SET @Maior = @N2;
IF @N3 > @Maior SET @Maior = @N3;

SET @Menor = @N1;

IF @N2 < @Menor SET @Menor = @N2;
IF @N3 < @Menor SET @Menor = @N3;

PRINT 'O maior é ' + CAST (@Maior AS VARCHAR) + ' e o menor é ' + CAST (@Menor AS VARCHAR)

--DECLARE @N1 INT = 25;
--DECLARE @N2 INT = 32;
--DECLARE @N3 INT = 52;

--SELECT 
--    (SELECT MAX(v) FROM (VALUES (@N1), (@N2), (@N3)) AS Valor(v)) AS Maior,
--    (SELECT MIN(v) FROM (VALUES (@N1), (@N2), (@N3)) AS Valor(v)) AS Menor;

--c) Fazer um algoritmo que calcule os 15 primeiros termos da série
--1,1,2,3,5,8,13,21,...
--E calcule a soma dos 15 termos

DECLARE @Termos INT = 15;
DECLARE @Troca INT;

WITH Fibo AS (
	SELECT 
		1 AS Passo,
		CAST(1 AS BIGINT) AS Atual,
		CAST(0 AS BIGINT) AS Anterior
		
	UNION ALL
	
	SELECT 
		Passo + 1,
        Atual + Anterior, 
        Atual
	FROM Fibo
	WHERE Passo < @Termos
)

SELECT 
    (SELECT STRING_AGG(Atual, ', ') FROM Fibo) AS 'Série de Fibonacci',
    SUM(Atual) AS 'Soma dos 15 Termos'
FROM Fibo;

-- d) Fazer um algoritmo que separa uma frase, colocando todas as letras em maiúsculo e em
-- minúsculo (Usar funções UPPER e LOWER)

DECLARE @Frase AS VARCHAR(100) = 'o rato roeu A MINHA ROUPA DO REI de RoMa'

SELECT
	@Frase AS 'Frase original',
	UPPER(@Frase) AS 'TUDO MAIUSCULO',
	LOWER(@Frase) AS 'tudo minusculo'

-- e) Fazer um algoritmo que inverta uma palavra (Usar a função SUBSTRING)

--SELECT REVERSE('SQL SERVER');

DECLARE @Palavra VARCHAR(50) = 'SQL SERVER';
DECLARE @PalavraInvertida VARCHAR(50) = '';
DECLARE @Tamanho INT;

SET @Tamanho = LEN(@Palavra);

WHILE @Tamanho > 0
BEGIN
    SET @PalavraInvertida = @PalavraInvertida + SUBSTRING(@Palavra, @Tamanho, 1);
    SET @Tamanho = @Tamanho - 1;
END

SELECT 
    @Palavra AS Original, 
    @PalavraInvertida AS Invertida;

-- f) Considerando a tabela abaixo, gere uma massa de dados, com 100 registros, para fins de teste
-- com as regras estabelecidas (Não usar constraints na criação da tabela)

-- Computador
-- ID INT (PK) / Marca VARCHAR(40) / QtdRAM INT / TipoHD VARCHAR(10) / QtdHD INT / FreqCPU DECIMAL(7,2)

-- • ID incremental a iniciar de 10001
-- • Marca segue o padrão simples, Marca 1, Marca 2, Marca 3, etc.
-- • QtdRAM é um número aleatório* dentre os valores permitidos (2, 4, 8, 16)
-- • TipoHD segue o padrão:
--	o Se o ID dividido por 3 der resto 0, é HDD
--	o Se o ID dividido por 3 der resto 1, é SSD
--	o Se o ID dividido por 3 der resto 2, é M2 NVME
-- • QtdHD segue o padrão:
--	o Se o TipoHD for HDD, um valor aleatório* dentre os valores permitidos (500, 1000 ou 2000)
--	o Se o TipoHD for SSD, um valor aleatório* dentre os valores permitidos (128, 256, 512)
-- • FreqHD é um número aleatório* entre 1.70 e 3.20

--* Função RAND() gera números aleatórios entre 0 e 0,9999...

CREATE DATABASE GestaoComputador;
GO

USE GestaoComputador;
GO

CREATE TABLE Computador (
	ID INT,
	Marca VARCHAR(40),
	QtdRAM INT,
	TipoHD VARCHAR(10),
	QtdHD INT,
	FreqCPU DECIMAL(7,2)
)

DECLARE @ID AS INT = 10001;
DECLARE @Contador AS INT = 1;
DECLARE @Aleatorio AS FLOAT;

WHILE @Contador <= 100
	BEGIN 
		
		DECLARE @RAM INT;
		SET @Aleatorio = RAND();
		SET @RAM= CASE
			WHEN @Aleatorio < 0.25 THEN 2
			WHEN @Aleatorio < 0.50 THEN 4
			WHEN @Aleatorio < 0.75 THEN 8
			ELSE 16
		END;

	DECLARE @Tipo AS VARCHAR(10)
		SET @Tipo = CASE (@ID % 3)
			WHEN 0 THEN 'HDD'
			WHEN 1 THEN 'SSD'
			ELSE 'M2 NVME'
		END

	DECLARE @Capacidade AS INT;
	SET @Aleatorio = RAND();

	IF @Tipo = 'HDD'
		SET @Capacidade = CASE
			WHEN @Aleatorio < 0.33 THEN 500
			WHEN @Aleatorio < 0.66 THEN 1000
			ELSE 2000 END;
	ELSE
		SET @Capacidade = CASE
			WHEN @Aleatorio < 0.33 THEN 128
			WHEN @Aleatorio < 0.66 THEN 256
			ELSE 512 END;
			
	INSERT INTO Computador(ID, Marca, QtdRAM, TipoHD, QtdHD, FreqCPU)
	VALUES(
		@ID,
		'Marca ' + CAST(@Contador AS VARCHAR),
		@RAM,
		@Tipo,
		@Capacidade,
		ROUND((RAND() * (3.20 - 1.70)) + 1.70, 2)
		)

		SET @ID = @ID + 1;
		SET @Contador = @Contador + 1;
END;
	SELECT * FROM Computador;