from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, inspect, text


PASTA_ATUAL = Path(__file__).resolve().parent
ARQUIVO_CSV = PASTA_ATUAL / "perfil_banco.csv"
ARQUIVO_XLSX = PASTA_ATUAL / "perfil_banco.xlsx"

POSTGRES_HOST = "localhost"
POSTGRES_PORT = 5432
POSTGRES_DATABASE = "lh_nautical"
POSTGRES_USER = "postgres"
POSTGRES_PASSWORD = "postgres"

conexao = create_engine(
    f"postgresql+psycopg://{POSTGRES_USER}:{POSTGRES_PASSWORD}"
    f"@{POSTGRES_HOST}:{POSTGRES_PORT}/{POSTGRES_DATABASE}"
)


def gerar_perfil_banco():
    inspetor = inspect(conexao)
    tabelas = inspetor.get_table_names(schema="public")

    perfil_colunas = []
    resumo_tabelas = []

    for nome_tabela in tabelas:
        print(f"Analisando: {nome_tabela}")

        colunas = inspetor.get_columns(
            nome_tabela,
            schema="public",
        )

        query_linhas = text(
            f'SELECT COUNT(*) AS quantidade_linhas '
            f'FROM public."{nome_tabela}"'
        )

        quantidade_linhas = pd.read_sql(
            query_linhas,
            conexao,
        ).iloc[0]["quantidade_linhas"]

        resumo_tabelas.append({
            "tabela": nome_tabela,
            "linhas": quantidade_linhas,
            "colunas": len(colunas),
        })

        for coluna in colunas:
            nome_coluna = coluna["name"]
            tipo_coluna = str(coluna["type"])

            query = text(f'''\
                SELECT
                    COUNT(*) FILTER (
                        WHERE "{nome_coluna}" IS NULL
                    ) AS nulos,
                    COUNT(DISTINCT "{nome_coluna}") AS distintos
                FROM public."{nome_tabela}";
            ''')

            resultado = pd.read_sql(
                query,
                conexao,
            ).iloc[0]

            quantidade_nulos = resultado["nulos"]
            quantidade_distintos = resultado["distintos"]
            quantidade_preenchidos = quantidade_linhas - quantidade_nulos
            quantidade_repeticoes = quantidade_preenchidos - quantidade_distintos

            percentual_nulos = (
                quantidade_nulos / quantidade_linhas * 100
                if quantidade_linhas > 0
                else 0
            )

            percentual_unicidade = (
                quantidade_distintos / quantidade_preenchidos * 100
                if quantidade_preenchidos > 0
                else 0
            )

            perfil_colunas.append({
                "tabela": nome_tabela,
                "coluna": nome_coluna,
                "tipo": tipo_coluna,
                "total": quantidade_linhas,
                "preenchidos": quantidade_preenchidos,
                "nulos": quantidade_nulos,
                "%_nulos": round(percentual_nulos, 2),
                "distintos": quantidade_distintos,
                "repeticoes": quantidade_repeticoes,
                "%_unicidade": round(percentual_unicidade, 2),
            })

    df_perfil = pd.DataFrame(perfil_colunas)
    df_tabelas = pd.DataFrame(resumo_tabelas)

    df_perfil.to_csv(
        ARQUIVO_CSV,
        index=False,
        encoding="utf-8-sig",
    )

    with pd.ExcelWriter(
        ARQUIVO_XLSX,
        engine="openpyxl",
    ) as writer:
        df_tabelas.to_excel(
            writer,
            sheet_name="resumo_tabelas",
            index=False,
        )
        df_perfil.to_excel(
            writer,
            sheet_name="perfil_colunas",
            index=False,
        )

    print()
    print("Perfil concluído.")
    print(f"- {ARQUIVO_CSV}")
    print(f"- {ARQUIVO_XLSX}")


if __name__ == "__main__":
    gerar_perfil_banco()
