import math
import os

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression


POSTGRES_HOST = os.getenv("POSTGRES_HOST", "localhost")
POSTGRES_PORT = int(os.getenv("POSTGRES_PORT", "5432"))
POSTGRES_DATABASE = os.getenv("POSTGRES_DATABASE", "lh_nautical")
POSTGRES_USER = os.getenv("POSTGRES_USER", "postgres")
POSTGRES_PASSWORD = os.getenv("POSTGRES_PASSWORD", "postgres")


SQL_Q6 = """
SELECT
    products.id AS product_id,
    products.name AS product_name,
    product_variants.id AS product_variant_id,
    order_items.id AS order_item_id,
    order_items.order_id,
    order_items.quantity,
    orders.status AS order_status,
    orders.channel,
    orders.placed_at,
    orders.placed_at::date AS data_venda
FROM products
INNER JOIN product_variants
    ON product_variants.product_id = products.id
INNER JOIN order_items
    ON order_items.product_variant_id = product_variants.id
INNER JOIN orders
    ON orders.id = order_items.order_id
WHERE products.name = 'Bússola de Bordo 702';
"""


def carregar_dados_q6(conexao=None):
    fechar_conexao = False

    if conexao is None:
        import psycopg2

        conexao = psycopg2.connect(
            host=POSTGRES_HOST,
            port=POSTGRES_PORT,
            dbname=POSTGRES_DATABASE,
            user=POSTGRES_USER,
            password=POSTGRES_PASSWORD,
        )
        fechar_conexao = True

    cursor = conexao.cursor()

    try:
        cursor.execute(SQL_Q6)
        colunas = [descricao[0] for descricao in cursor.description]
        dados = cursor.fetchall()
        q6_bussola = pd.DataFrame(dados, columns=colunas)
    finally:
        cursor.close()
        if fechar_conexao:
            conexao.close()

    return q6_bussola


def validar_dataset(q6_bussola):
    print("\n==========================================")
    print("DATASET Q6 - BÚSSOLA DE BORDO 702")
    print("==========================================")
    print("\nQuantidade de linhas e colunas:")
    print(q6_bussola.shape)
    print("\nStatus encontrados:")
    print(q6_bussola["order_status"].value_counts(dropna=False))
    print("\nOrder items duplicados:")
    print(q6_bussola["order_item_id"].duplicated().sum())
    print("\nValores nulos por coluna:")
    print(q6_bussola.isnull().sum())
    print("\nResumo da coluna quantity:")
    print(q6_bussola["quantity"].describe())
    print("\nQuantidades menores ou iguais a zero:")
    print((q6_bussola["quantity"] <= 0).sum())


def preparar_base_temporal(q6_bussola):
    dados = q6_bussola.copy()
    dados["data_venda"] = pd.to_datetime(dados["data_venda"])
    dados["mes_venda"] = (
        dados["data_venda"].dt.to_period("M").dt.to_timestamp()
    )

    todos_meses = pd.date_range(
        start=dados["mes_venda"].min(),
        end="2026-03-01",
        freq="MS",
    )

    return dados, todos_meses


def preparar_vendas_mensais(dados, todos_meses):
    vendas_mensais = (
        dados.groupby("mes_venda", as_index=False)
        .agg(quantidade_vendida=("quantity", "sum"))
    )

    return (
        vendas_mensais
        .set_index("mes_venda")
        .reindex(todos_meses, fill_value=0)
        .rename_axis("mes_venda")
        .reset_index()
    )


def prever_media_movel(serie_treino, quantidade_meses=3, janela=3):
    historico = serie_treino.tolist()
    previsoes = []

    for _ in range(quantidade_meses):
        previsao = np.mean(historico[-janela:])
        previsoes.append(previsao)
        historico.append(previsao)

    return previsoes


def montar_resultado(teste, previsoes):
    resultado = teste[["mes_venda", "quantidade_vendida"]].copy()
    resultado = resultado.rename(
        columns={"quantidade_vendida": "quantidade_real"}
    )
    resultado["quantidade_prevista"] = previsoes
    resultado["erro"] = (
        resultado["quantidade_real"]
        - resultado["quantidade_prevista"]
    )
    resultado["erro_absoluto"] = resultado["erro"].abs()
    return resultado


def avaliar_media_movel(vendas_mensais):
    treino = vendas_mensais[
        vendas_mensais["mes_venda"] < "2026-01-01"
    ].copy()
    teste = vendas_mensais[
        vendas_mensais["mes_venda"].between(
            "2026-01-01", "2026-03-01"
        )
    ].copy()

    previsoes = prever_media_movel(
        treino["quantidade_vendida"],
        quantidade_meses=3,
        janela=3,
    )
    resultado = montar_resultado(teste, previsoes)

    total_real = resultado["quantidade_real"].sum()
    total_previsto = resultado["quantidade_prevista"].sum()

    return {
        "resultado": resultado,
        "treino": treino,
        "mae": resultado["erro_absoluto"].mean(),
        "total_real": total_real,
        "total_previsto": total_previsto,
        "total_previsto_arredondado": round(total_previsto),
    }


def criar_features(datas, primeiro_mes):
    datas = pd.Series(pd.to_datetime(datas)).reset_index(drop=True)
    indice_tempo = (
        (datas.dt.year - primeiro_mes.year) * 12
        + (datas.dt.month - primeiro_mes.month)
    )

    features = pd.DataFrame({"indice_tempo": indice_tempo})

    for mes in range(2, 13):
        features[f"mes_{mes:02d}"] = (
            datas.dt.month == mes
        ).astype(int)

    return features


def avaliar_tendencia_sazonal(vendas_mensais):
    treino = vendas_mensais[
        vendas_mensais["mes_venda"] < "2026-01-01"
    ].copy()
    teste = vendas_mensais[
        vendas_mensais["mes_venda"].between(
            "2026-01-01", "2026-03-01"
        )
    ].copy()

    primeiro_mes = vendas_mensais["mes_venda"].min()
    x_treino = criar_features(treino["mes_venda"], primeiro_mes)
    y_treino = treino["quantidade_vendida"].reset_index(drop=True)
    x_teste = criar_features(teste["mes_venda"], primeiro_mes)

    modelo = LinearRegression()
    modelo.fit(x_treino, y_treino)

    resultado = montar_resultado(
        teste,
        modelo.predict(x_teste),
    )

    return {
        "resultado": resultado,
        "treino": treino,
        "mae": resultado["erro_absoluto"].mean(),
    }


def imprimir_resultado_baseline(nome_cenario, avaliacao):
    print("\n==========================================")
    print(f"BASELINE PEDIDO - {nome_cenario}")
    print("==========================================")
    print("\nÚltimos 3 meses reais usados para iniciar a previsão:")
    print(avaliacao["treino"].tail(3).to_string(index=False))
    print("\nValores reais e previstos:")
    print(
        avaliacao["resultado"].to_string(
            index=False,
            formatters={
                "quantidade_prevista": lambda v: f"{v:.2f}",
                "erro": lambda v: f"{v:.2f}",
                "erro_absoluto": lambda v: f"{v:.2f}",
            },
        )
    )
    print("\nTotal real no primeiro trimestre de 2026:")
    print(f"{avaliacao['total_real']:.2f} unidades")
    print("\nTotal previsto no primeiro trimestre de 2026:")
    print(f"{avaliacao['total_previsto']:.2f} unidades")
    print("\nTotal previsto arredondado:")
    print(avaliacao["total_previsto_arredondado"])
    print("\nErro absoluto médio (MAE):")
    print(f"{math.floor(avaliacao['mae'] + 0.5)} unidades")


def imprimir_resultado_sazonal(nome_cenario, avaliacao):
    treino = avaliacao["treino"]
    print("\n==========================================")
    print(f"ANÁLISE COMPLEMENTAR SAZONAL - {nome_cenario}")
    print("==========================================")
    print(
        "Período de treino: "
        f"{treino['mes_venda'].min():%m/%Y} até 12/2025"
    )
    print(f"Meses utilizados no treino: {len(treino)}")
    print("\nValores reais e previstos:")
    print(
        avaliacao["resultado"].to_string(
            index=False,
            formatters={
                "quantidade_prevista": lambda v: f"{v:.2f}",
                "erro": lambda v: f"{v:.2f}",
                "erro_absoluto": lambda v: f"{v:.2f}",
            },
        )
    )
    print("\nMAE:")
    print(f"{avaliacao['mae']:.2f} unidades")


def plotar_resultado(ax, resultado, titulo):
    meses = resultado["mes_venda"].dt.strftime("%m/%Y")
    ax.plot(
        meses,
        resultado["quantidade_real"],
        marker="o",
        label="Quantidade real",
    )
    ax.plot(
        meses,
        resultado["quantidade_prevista"],
        marker="o",
        label="Quantidade prevista",
    )
    ax.set_title(titulo)
    ax.set_xlabel("Mês")
    ax.set_ylabel("Quantidade")
    ax.grid(alpha=0.3)
    ax.legend()


def gerar_painel_graficos(
    baseline_todos,
    baseline_paid,
    sazonal_todos,
    sazonal_paid,
    caminho_saida="q6_comparacao_previsoes.png",
    mostrar=True,
):
    fig, axes = plt.subplots(2, 2, figsize=(16, 10))

    plotar_resultado(
        axes[0, 0],
        baseline_todos["resultado"],
        "PEDIDO — Média móvel de 3 meses\nTodos os status de orders",
    )
    plotar_resultado(
        axes[0, 1],
        baseline_paid["resultado"],
        "PEDIDO — Média móvel de 3 meses\nApenas orders paid",
    )
    plotar_resultado(
        axes[1, 0],
        sazonal_todos["resultado"],
        "COMPLEMENTAR — Tendência + sazonalidade\nTodos os status de orders",
    )
    plotar_resultado(
        axes[1, 1],
        sazonal_paid["resultado"],
        "COMPLEMENTAR — Tendência + sazonalidade\nApenas orders paid",
    )

    fig.suptitle(
        "Q6 — Previsão de demanda da Bússola de Bordo 702\n"
        "Linha superior: resposta pedida | "
        "Linha inferior: análise complementar sazonal",
        fontsize=15,
    )
    fig.tight_layout(rect=(0, 0, 1, 0.93))
    fig.savefig(caminho_saida, dpi=160, bbox_inches="tight")

    if mostrar:
        plt.show()
    else:
        plt.close(fig)


def executar_q6(
    q6_bussola=None,
    conexao=None,
    caminho_grafico="q6_comparacao_previsoes.png",
    mostrar_graficos=True,
):
    if q6_bussola is None:
        q6_bussola = carregar_dados_q6(conexao)

    validar_dataset(q6_bussola)
    q6_bussola, todos_meses = preparar_base_temporal(q6_bussola)

    q6_paid = q6_bussola[
        q6_bussola["order_status"] == "paid"
    ].copy()

    vendas_mensais_todos = preparar_vendas_mensais(
        q6_bussola, todos_meses
    )
    vendas_mensais_paid = preparar_vendas_mensais(
        q6_paid, todos_meses
    )

    baseline_todos = avaliar_media_movel(vendas_mensais_todos)
    baseline_paid = avaliar_media_movel(vendas_mensais_paid)
    sazonal_todos = avaliar_tendencia_sazonal(vendas_mensais_todos)
    sazonal_paid = avaliar_tendencia_sazonal(vendas_mensais_paid)

    imprimir_resultado_baseline(
        "TODOS OS STATUS DE ORDERS", baseline_todos
    )
    imprimir_resultado_baseline(
        "APENAS ORDERS COM STATUS PAID", baseline_paid
    )
    imprimir_resultado_sazonal(
        "TODOS OS STATUS DE ORDERS", sazonal_todos
    )
    imprimir_resultado_sazonal(
        "APENAS ORDERS COM STATUS PAID", sazonal_paid
    )

    print("\n==========================================")
    print("RESUMO Q6")
    print("==========================================")
    print(
        "\nResposta pedida - Todos os status: "
        f"{baseline_todos['total_previsto']:.2f} "
        f"(arredondado: {baseline_todos['total_previsto_arredondado']})"
    )
    print(
        "Comparação complementar - Apenas paid: "
        f"{baseline_paid['total_previsto']:.2f} "
        f"(arredondado: {baseline_paid['total_previsto_arredondado']})"
    )
    print(
        "\nMAE - Média móvel | Todos os status: "
        f"{baseline_todos['mae']:.2f}"
    )
    print(
        "MAE - Média móvel | Apenas paid: "
        f"{baseline_paid['mae']:.2f}"
    )
    print(
        "MAE - Tendência + sazonalidade | Todos os status: "
        f"{sazonal_todos['mae']:.2f}"
    )
    print(
        "MAE - Tendência + sazonalidade | Apenas paid: "
        f"{sazonal_paid['mae']:.2f}"
    )

    gerar_painel_graficos(
        baseline_todos,
        baseline_paid,
        sazonal_todos,
        sazonal_paid,
        caminho_saida=caminho_grafico,
        mostrar=mostrar_graficos,
    )

    return {
        "baseline_todos_status": baseline_todos,
        "baseline_paid": baseline_paid,
        "sazonal_todos_status": sazonal_todos,
        "sazonal_paid": sazonal_paid,
        "caminho_grafico": caminho_grafico,
    }


if __name__ == "__main__":
    executar_q6()
