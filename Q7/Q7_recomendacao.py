import os

import pandas as pd
import numpy as np
from sklearn.metrics.pairwise import cosine_similarity


NOME_PRODUTO_REFERENCIA = "Motor de Popa 1949"

# Ajustes apenas para apresentação/saída analítica.
# Os valores originais em products.name permanecem preservados no banco.
# A descrição dos registros permite identificar a família do produto, mas não
# reconstruir com segurança o nome comercial/código original completo.
NOMES_ANALITICOS_POR_PRODUCT_ID = {
    342: "Cabo Náutico",
    187: "Defesa cilíndrica",
}


# SQLs usados apenas para carregar os DataFrames diretamente do banco.
# A lógica do recomendador continua em pandas / numpy / sklearn.

SQL_BASE_INTERACOES = """
SELECT
    order_items.id AS order_item_id,
    order_items.order_id,
    orders.customer_id,
    orders.status AS order_status,
    orders.channel AS order_channel,
    order_items.product_variant_id,
    product_variants.product_id,
    products.name AS product_name
FROM order_items
INNER JOIN orders
    ON orders.id = order_items.order_id
INNER JOIN product_variants
    ON product_variants.id = order_items.product_variant_id
INNER JOIN products
    ON products.id = product_variants.product_id
ORDER BY order_items.id;
"""


SQL_CUSTOMERS = """
SELECT
    customers.id AS customer_id
FROM customers
ORDER BY customers.id;
"""


SQL_PRODUCTS_TODOS = """
SELECT
    products.id AS product_id,
    products.name AS product_name
FROM products
ORDER BY products.id;
"""


SQL_PRODUCTS_RECOMENDAVEIS = """
SELECT
    products.id AS product_id,
    products.name AS product_name,
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = TRUE
    ) AS variants_active,
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = FALSE
    ) AS variants_inactive
FROM products
INNER JOIN product_variants
    ON product_variants.product_id = products.id
GROUP BY
    products.id,
    products.name
HAVING
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = TRUE
    ) > 0
ORDER BY products.id;
"""


def consultar(conexao, sql):
    """Executa uma consulta usando qualquer conexão DB-API compatível."""
    cursor = conexao.cursor()

    try:
        cursor.execute(sql)
        colunas = [descricao[0] for descricao in cursor.description]
        dados = cursor.fetchall()
    finally:
        cursor.close()

    return pd.DataFrame(dados, columns=colunas)


def carregar_dados_banco(conexao):
    """Carrega os quatro DataFrames necessários diretamente do banco."""
    q7_base = consultar(conexao, SQL_BASE_INTERACOES)
    customers = consultar(conexao, SQL_CUSTOMERS)
    products_todos = consultar(conexao, SQL_PRODUCTS_TODOS)
    products_recomendaveis = consultar(
        conexao,
        SQL_PRODUCTS_RECOMENDAVEIS,
    )

    return (
        q7_base,
        customers,
        products_todos,
        products_recomendaveis,
    )


def aplicar_nomes_analiticos(ranking):
    """
    Ajusta somente o nome exibido no ranking.

    O banco e os DataFrames de origem continuam com o valor cadastral original.
    """
    ranking = ranking.copy()

    nomes_ajustados = ranking["product_id"].map(
        NOMES_ANALITICOS_POR_PRODUCT_ID
    )

    ranking["product_name"] = nomes_ajustados.fillna(
        ranking["product_name"]
    )

    return ranking


def obter_product_id(produtos, nome_produto):
    encontrados = (
        produtos[
            produtos["product_name"].eq(nome_produto)
        ]["product_id"]
        .drop_duplicates()
    )

    if len(encontrados) != 1:
        raise ValueError(
            f'Esperado um product_id para "{nome_produto}". '
            f"Encontrados: {len(encontrados)}"
        )

    return int(encontrados.iloc[0])


def construir_matriz(
    interacoes,
    coluna_interacao,
    produtos,
    customers,
):
    positivos = (
        interacoes[
            interacoes[coluna_interacao] == 1
        ][["customer_id", "product_id"]]
        .drop_duplicates()
        .copy()
    )

    positivos["valor"] = 1

    matriz = positivos.pivot_table(
        index="customer_id",
        columns="product_id",
        values="valor",
        aggfunc="max",
        fill_value=0,
    )

    matriz = matriz.reindex(
        index=customers["customer_id"].tolist(),
        columns=produtos["product_id"].tolist(),
        fill_value=0,
    )

    matriz.index.name = "customer_id"
    matriz.columns.name = "product_id"

    return positivos, matriz.fillna(0).astype(int)


def calcular_ranking(
    matriz_customer_product,
    produtos,
    nome_produto_referencia,
    quantidade_produtos=5,
):
    produto_referencia_id = obter_product_id(
        produtos,
        nome_produto_referencia,
    )

    matriz_product_customer = (
        matriz_customer_product
        .T
        .astype(float)
    )

    vetor_referencia = (
        matriz_product_customer
        .loc[[produto_referencia_id]]
        .to_numpy()
    )

    if np.count_nonzero(vetor_referencia) == 0:
        raise ValueError(
            "O produto de referência não possui interação no cenário."
        )

    similaridades = cosine_similarity(
        matriz_product_customer.to_numpy(),
        vetor_referencia,
    ).ravel()

    clientes_em_comum = (
        matriz_product_customer.to_numpy()
        @ vetor_referencia.ravel()
    ).astype(int)

    quantidade_clientes = (
        matriz_customer_product
        .sum(axis=0)
        .reindex(matriz_product_customer.index)
        .to_numpy()
        .astype(int)
    )

    ranking = pd.DataFrame({
        "product_id": matriz_product_customer.index,
        "similaridade_cosseno": similaridades,
        "clientes_em_comum": clientes_em_comum,
        "quantidade_clientes": quantidade_clientes,
    })

    ranking = ranking[
        ranking["product_id"] != produto_referencia_id
    ].copy()

    ranking = ranking.merge(
        produtos[["product_id", "product_name"]],
        on="product_id",
        how="left",
        validate="one_to_one",
    )

    ranking = aplicar_nomes_analiticos(ranking)

    return (
        ranking
        .sort_values(
            by=[
                "similaridade_cosseno",
                "clientes_em_comum",
                "product_id",
            ],
            ascending=[False, False, True],
        )
        .head(quantidade_produtos)
        .reset_index(drop=True)
    )


def executar_q7(
    q7_base=None,
    customers=None,
    products_todos=None,
    products_recomendaveis=None,
    conexao=None,
    nome_produto_referencia=NOME_PRODUTO_REFERENCIA,
    quantidade_produtos=5,
):
    """
    Executa a Q7 de duas formas:

    1. Notebook: passe uma conexão em `conexao` e os DataFrames são carregados
       diretamente das tabelas do banco.
    2. DataFrames prontos: passe q7_base, customers, products_todos e
       products_recomendaveis.
    """

    dataframes_recebidos = [
        q7_base,
        customers,
        products_todos,
        products_recomendaveis,
    ]

    if conexao is not None:
        if all(dataframe is None for dataframe in dataframes_recebidos):
            (
                q7_base,
                customers,
                products_todos,
                products_recomendaveis,
            ) = carregar_dados_banco(conexao)
        elif any(dataframe is None for dataframe in dataframes_recebidos):
            raise ValueError(
                "Ao usar DataFrames, informe os quatro; ou passe apenas conexao."
            )
    elif any(dataframe is None for dataframe in dataframes_recebidos):
        raise ValueError(
            "Informe conexao=... ou os quatro DataFrames necessários para a Q7."
        )

    # 1 - Validação da base

    colunas_esperadas = [
        "order_item_id",
        "order_id",
        "customer_id",
        "order_status",
        "order_channel",
        "product_variant_id",
        "product_id",
        "product_name",
    ]

    colunas_ausentes = [
        coluna
        for coluna in colunas_esperadas
        if coluna not in q7_base.columns
    ]

    if colunas_ausentes:
        raise ValueError(
            "Colunas ausentes em q7_base: "
            + ", ".join(colunas_ausentes)
        )

    if q7_base["order_item_id"].duplicated().any():
        raise ValueError("order_item_id duplicado na base da Q7.")

    if customers["customer_id"].duplicated().any():
        raise ValueError(
            "customer_id duplicado no universo de customers."
        )

    if products_todos["product_id"].duplicated().any():
        raise ValueError(
            "product_id duplicado no universo de products."
        )

    if products_recomendaveis["product_id"].duplicated().any():
        raise ValueError(
            "product_id duplicado nos produtos recomendáveis."
        )

    # 2 - Normalização

    q7_base = q7_base.copy()

    q7_base["order_status"] = (
        q7_base["order_status"]
        .astype("string")
        .str.strip()
        .str.lower()
    )

    q7_base["order_channel"] = (
        q7_base["order_channel"]
        .astype("string")
        .str.strip()
        .str.lower()
    )

    # Os ids 342 e 187 permanecem com products.name = 'asdf' na base bruta.
    # Na saída analítica usamos apenas a família inferida pela descrição.
    # Não adicionamos código/modelo porque ele não pode ser reconstruído com
    # segurança a partir das informações disponíveis.
    quantidade_nomes_analiticos = len(NOMES_ANALITICOS_POR_PRODUCT_ID)

    print(
        "\nQualidade cadastral: ",
        quantidade_nomes_analiticos,
        " produto(s) possuem nome cadastral inconsistente. ",
        "O valor bruto foi preservado e apenas o nome exibido no ranking ",
        "foi padronizado pela família identificada na descrição.",
        sep="",
    )

    # 3 - Uma presença por order e product

    q7_order_product = (
        q7_base[
            [
                "order_id",
                "customer_id",
                "order_status",
                "order_channel",
                "product_id",
            ]
        ]
        .drop_duplicates(
            subset=["order_id", "product_id"]
        )
        .copy()
    )

    # 4 - Flags de interação
    # teve_interacao = TODOS os status, inclusive draft.
    # teve_paid = somente orders.status = 'paid'.

    q7_order_product["teve_interacao"] = 1

    q7_order_product["teve_paid"] = (
        q7_order_product["order_status"]
        .eq("paid")
        .astype(int)
    )

    q7_order_product["teve_interacao_pos"] = (
        q7_order_product["order_channel"]
        .eq("pos")
        .astype(int)
    )

    q7_order_product["teve_interacao_ecommerce"] = (
        q7_order_product["order_channel"]
        .eq("ecommerce")
        .astype(int)
    )

    q7_order_product["teve_paid_pos"] = (
        q7_order_product["order_status"].eq("paid")
        & q7_order_product["order_channel"].eq("pos")
    ).astype(int)

    q7_order_product["teve_paid_ecommerce"] = (
        q7_order_product["order_status"].eq("paid")
        & q7_order_product["order_channel"].eq("ecommerce")
    ).astype(int)

    colunas_flags = [
        "teve_interacao",
        "teve_paid",
        "teve_interacao_pos",
        "teve_interacao_ecommerce",
        "teve_paid_pos",
        "teve_paid_ecommerce",
    ]

    # 5 - Uma linha por customer e product

    q7_interacoes = (
        q7_order_product
        .groupby(
            ["customer_id", "product_id"],
            as_index=False,
        )[colunas_flags]
        .max()
    )

    if q7_interacoes.duplicated(
        subset=["customer_id", "product_id"]
    ).any():
        raise ValueError(
            "A granularidade customer_id + product_id não ficou única."
        )

    # 6 - Resposta literal da Q7
    # Todos os canais + todos os status, incluindo draft.

    positivos_literal, matriz_literal = construir_matriz(
        q7_interacoes,
        "teve_interacao",
        products_todos,
        customers,
    )

    ranking_literal = calcular_ranking(
        matriz_literal,
        products_todos,
        nome_produto_referencia,
        quantidade_produtos,
    )

    print("\nQ7 - CENÁRIO LITERAL")
    print("Todos os canais + todos os status, incluindo draft")
    print("Dimensão da matriz:", matriz_literal.shape)
    print(ranking_literal.to_string(index=False))

    # 7 - Cenários complementares

    cenarios = {
        "Todos os canais + todos os status": "teve_interacao",
        "Todos os canais + paid": "teve_paid",
        "Ecommerce + todos os status": "teve_interacao_ecommerce",
        "Ecommerce + paid": "teve_paid_ecommerce",
    }

    resultados_cenarios = {}

    for nome_cenario, coluna_interacao in cenarios.items():
        positivos, matriz = construir_matriz(
            q7_interacoes,
            coluna_interacao,
            products_recomendaveis,
            customers,
        )

        ranking = calcular_ranking(
            matriz,
            products_recomendaveis,
            nome_produto_referencia,
            quantidade_produtos,
        )

        resultados_cenarios[nome_cenario] = {
            "positivos": positivos,
            "matriz": matriz,
            "ranking": ranking,
        }

        print("\n", nome_cenario)
        print(ranking.to_string(index=False))

    return {
        "q7_base": q7_base,
        "q7_interacoes": q7_interacoes,
        "positivos_literal": positivos_literal,
        "matriz_literal": matriz_literal,
        "ranking_literal": ranking_literal,
        "cenarios": resultados_cenarios,
    }


def conectar_banco_local():
    """
    Conexão usada somente ao executar este arquivo diretamente.

    As variáveis de ambiente permitem trocar os dados de conexão sem editar
    o código. Os valores padrão correspondem ao banco local do projeto.
    """
    try:
        import psycopg2
    except ImportError as erro:
        raise RuntimeError(
            "Para testar localmente, instale psycopg2-binary: "
            "python -m pip install psycopg2-binary"
        ) from erro

    return psycopg2.connect(
        host=os.getenv("POSTGRES_HOST", "localhost"),
        port=int(os.getenv("POSTGRES_PORT", "5432")),
        dbname=os.getenv("POSTGRES_DATABASE", "lh_nautical"),
        user=os.getenv("POSTGRES_USER", "postgres"),
        password=os.getenv("POSTGRES_PASSWORD", "postgres"),
    )


if __name__ == "__main__":
    conexao_local = conectar_banco_local()

    try:
        executar_q7(conexao=conexao_local)
    finally:
        conexao_local.close()
