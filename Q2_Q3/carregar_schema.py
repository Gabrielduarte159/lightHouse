import csv
import os

import psycopg
from psycopg import sql


PASTA_ATUAL = os.path.dirname(os.path.abspath(__file__))
DIRETORIO_CSV = os.path.join(PASTA_ATUAL, "csvs")
ARQUIVO_SCHEMA = os.path.join(PASTA_ATUAL, "schema.sql")

# Configurações do Banco de dados (Está desprotegido já que é só para análise)
POSTGRES_HOST = "localhost"
POSTGRES_PORT = 5432
POSTGRES_DATABASE = "lh_nautical"
POSTGRES_USER = "postgres"
POSTGRES_PASSWORD = "postgres"

## Parte 1 — Arquivos de entrada e schema

def listar_arquivos_csv():
    arquivos_csv = [
        os.path.join(DIRETORIO_CSV, nome)
        for nome in os.listdir(DIRETORIO_CSV)
        if nome.lower().endswith(".csv")
    ]

    return sorted(arquivos_csv)

def validar_arquivos_entrada():
    if not os.path.isdir(DIRETORIO_CSV):
        raise FileNotFoundError(
            f"Diretório de CSVs não encontrado: {DIRETORIO_CSV}"
        )

    if not os.path.isfile(ARQUIVO_SCHEMA):
        raise FileNotFoundError(
            f"Arquivo schema.sql não encontrado: {ARQUIVO_SCHEMA}"
        )

    arquivos_csv = listar_arquivos_csv()

    if not arquivos_csv:
        raise FileNotFoundError(
            f"Nenhum arquivo CSV encontrado em: {DIRETORIO_CSV}"
        )

    print("Arquivos de entrada encontrados corretamente.")
    print(f"Schema: {ARQUIVO_SCHEMA}")
    print(f"CSVs encontrados: {len(arquivos_csv)}")

    return arquivos_csv

def ler_schema():
    with open(ARQUIVO_SCHEMA, "r", encoding="utf-8") as arquivo:
        schema_sql = arquivo.read()

    if not schema_sql.strip():
        raise ValueError("O arquivo schema.sql está vazio.")

    return schema_sql

## Parte 2 — Conexão e validação do banco

def conectar_postgresql():
    return psycopg.connect(
        host=POSTGRES_HOST,
        port=POSTGRES_PORT,
        dbname=POSTGRES_DATABASE,
        user=POSTGRES_USER,
        password=POSTGRES_PASSWORD,
    )

def testar_conexao():
    with conectar_postgresql() as conexao:
        with conexao.cursor() as cursor:
            cursor.execute("SELECT version();")
            versao = cursor.fetchone()[0]

    print("Conexão com PostgreSQL realizada com sucesso.")
    print(versao)

def obter_tabelas_public(cursor):
    cursor.execute("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
          AND table_type = 'BASE TABLE'
        ORDER BY table_name;
    """)

    return {
        linha[0]
        for linha in cursor.fetchall()
    }

def validar_banco_vazio(cursor):
    tabelas_existentes = obter_tabelas_public(cursor)

    if tabelas_existentes:
        raise RuntimeError(
            "O banco PostgreSQL não está vazio. "
            "Reinicie o ambiente de teste antes de executar "
            "uma nova carga completa."
        )

def validar_tabelas_criadas(cursor, arquivos_csv):
    tabelas_esperadas = {
        os.path.splitext(os.path.basename(caminho_csv))[0]
        for caminho_csv in arquivos_csv
    }

    tabelas_criadas = obter_tabelas_public(cursor)

    tabelas_faltando = tabelas_esperadas - tabelas_criadas
    tabelas_extras = tabelas_criadas - tabelas_esperadas

    if tabelas_faltando or tabelas_extras:
        mensagem = [
            "O schema criado não corresponde aos CSVs de origem."
        ]

        if tabelas_faltando:
            mensagem.append(
                "Tabelas faltando: "
                + ", ".join(sorted(tabelas_faltando))
            )

        if tabelas_extras:
            mensagem.append(
                "Tabelas sem CSV correspondente: "
                + ", ".join(sorted(tabelas_extras))
            )

        raise RuntimeError("\n".join(mensagem))

    return len(tabelas_criadas)

## Parte 3 — Carga e conferência dos CSVs

def contar_linhas_csv(caminho_csv):
    with open(
        caminho_csv,
        "r",
        encoding="utf-8-sig",
        newline="",
    ) as arquivo:
        leitor = csv.reader(arquivo)

        next(leitor, None)

        return sum(
            1
            for _ in leitor
        )

def carregar_csv(cursor, caminho_csv):
    nome_tabela = os.path.splitext(
        os.path.basename(caminho_csv)
    )[0]

    comando_copy = sql.SQL("""
        COPY {} FROM STDIN
        WITH (
            FORMAT CSV,
            HEADER TRUE,
            ENCODING 'UTF8'
        );
    """).format(
        sql.Identifier(nome_tabela)
    )

    with cursor.copy(comando_copy) as operacao_copy:
        with open(caminho_csv, "rb") as arquivo_csv:
            while True:
                bloco = arquivo_csv.read(1024 * 1024)

                if not bloco:
                    break

                operacao_copy.write(bloco)

    return nome_tabela

def contar_linhas_tabela(cursor, nome_tabela):
    comando = sql.SQL(
        "SELECT COUNT(*) FROM {};"
    ).format(
        sql.Identifier(nome_tabela)
    )

    cursor.execute(comando)

    return cursor.fetchone()[0]

## Parte 4 — Execução da carga

def executar_carga_completa(schema_sql, arquivos_csv):
    resultados = []

    try:
        with conectar_postgresql() as conexao:
            with conexao.cursor() as cursor:
                validar_banco_vazio(cursor)

                cursor.execute(schema_sql)

                quantidade_tabelas = validar_tabelas_criadas(
                    cursor,
                    arquivos_csv,
                )

                print(
                    f"Tabelas criadas e validadas: "
                    f"{quantidade_tabelas}"
                )

                total_arquivos = len(arquivos_csv)

                print()
                print("Iniciando carregamento dos CSVs...")

                for indice, caminho_csv in enumerate(
                    arquivos_csv,
                    start=1,
                ):
                    nome_tabela = carregar_csv(
                        cursor,
                        caminho_csv,
                    )

                    linhas_csv = contar_linhas_csv(
                        caminho_csv
                    )

                    linhas_postgresql = contar_linhas_tabela(
                        cursor,
                        nome_tabela,
                    )

                    if linhas_csv != linhas_postgresql:
                        raise RuntimeError(
                            f"Falha na validação de "
                            f"{nome_tabela}: "
                            f"CSV possui {linhas_csv} linhas "
                            f"e PostgreSQL possui "
                            f"{linhas_postgresql}."
                        )

                    resultados.append(
                        {
                            "tabela": nome_tabela,
                            "linhas_csv": linhas_csv,
                            "linhas_postgresql": linhas_postgresql,
                        }
                    )

                    print(
                        f"[{indice:02}/{total_arquivos}] "
                        f"{nome_tabela}: "
                        f"{linhas_postgresql} linhas - OK"
                    )

    except Exception:
        print()
        print("Falha durante a carga.")
        print(
            "A transação foi revertida "
            "para evitar uma carga parcial."
        )

        raise

    return resultados

def exibir_resumo(resultados):
    total_tabelas = len(resultados)

    total_linhas_csv = sum(
        resultado["linhas_csv"]
        for resultado in resultados
    )

    total_linhas_postgresql = sum(
        resultado["linhas_postgresql"]
        for resultado in resultados
    )

    print()
    print("=" * 60)
    print("PROCESSAMENTO CONCLUÍDO")
    print("=" * 60)
    print(f"Tabelas carregadas:       {total_tabelas}")
    print(f"Linhas nos CSVs:          {total_linhas_csv}")
    print(f"Linhas no PostgreSQL:     {total_linhas_postgresql}")
    print("Validação origem/destino: OK")
    print("=" * 60)

## Parte 5 — Execução principal

if __name__ == "__main__":
    arquivos_csv = validar_arquivos_entrada()

    schema_sql = ler_schema()

    print(
        f"Schema carregado: "
        f"{len(schema_sql)} caracteres."
    )

    testar_conexao()

    resultados = executar_carga_completa(
        schema_sql,
        arquivos_csv,
    )

    exibir_resumo(resultados)
