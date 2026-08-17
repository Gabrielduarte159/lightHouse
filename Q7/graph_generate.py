import pandas as pd
import matplotlib.pyplot as plt


# 1. RESULTADOS DOS CENÁRIOS

ranking_todas_orders = pd.DataFrame({
    "product_name": [
        "Motor de Popa 5331",
        "Cabo Náutico 2105",
        "Vela Mestra 1913",
        "Cabo Náutico 9048",
        "GPS Plotter 6249"
    ],
    "similaridade_cosseno": [
        0.256553,
        0.256239,
        0.255785,
        0.239332,
        0.237744
    ]
})


ranking_orders_paid = pd.DataFrame({
    "product_name": [
        "Vela Mestra 1913",
        "Cabo Náutico 2105",
        "Motor de Popa 6014",
        "Cabo Náutico",
        "Âncora Bruce 7665"
    ],
    "similaridade_cosseno": [
        0.204586,
        0.189809,
        0.187209,
        0.185391,
        0.185325
    ]
})


ranking_ecommerce_todas_orders = pd.DataFrame({
    "product_name": [
        "Motor de Popa 1540",
        "Hélice de Alumínio 5003",
        "GPS Plotter 6249",
        "Motor de Popa 6346",
        "Tinta Antifouling 3228"
    ],
    "similaridade_cosseno": [
        0.217788,
        0.197487,
        0.190449,
        0.185466,
        0.185064
    ]
})


ranking_ecommerce_paid = pd.DataFrame({
    "product_name": [
        "Motor de Popa 1540",
        "Hélice de Alumínio 5003",
        "Motor de Popa 6225",
        "Vela Mestra 1913",
        "GPS Pltoter 3205"
    ],
    "similaridade_cosseno": [
        0.168122,
        0.160656,
        0.156051,
        0.154637,
        0.154062
    ]
})


# 2. FUNÇÃO DO GRÁFICO

def plotar_ranking(
    eixo,
    dataframe,
    titulo
):
    dados = dataframe.sort_values(
        "similaridade_cosseno",
        ascending=True
    )

    barras = eixo.barh(
        dados["product_name"],
        dados["similaridade_cosseno"]
    )

    eixo.set_title(titulo)
    eixo.set_xlabel("Similaridade de Cosseno")
    eixo.set_xlim(0, 0.30)

    for barra, valor in zip(
        barras,
        dados["similaridade_cosseno"]
    ):
        eixo.text(
            valor + 0.003,
            barra.get_y() + barra.get_height() / 2,
            f"{valor:.3f}",
            va="center",
            fontsize=9
        )


# GRÁFICOS DOS RANKINGS DA Q7

def plotar_ranking(
    eixo,
    dataframe,
    titulo
):
    dados = dataframe.sort_values(
        "clientes_em_comum",
        ascending=True
    )

    barras = eixo.barh(
        dados["product_name"],
        dados["clientes_em_comum"]
    )

    eixo.set_title(
        titulo,
        fontsize=10
    )

    eixo.set_xlabel(
        "Clientes em comum",
        fontsize=9
    )

    eixo.tick_params(
        axis="both",
        labelsize=8
    )

    for barra, quantidade in zip(
        barras,
        dados["clientes_em_comum"]
    ):
        eixo.text(
            quantidade + 1,
            barra.get_y() + barra.get_height() / 2,
            f"{quantidade}",
            va="center",
            fontsize=8
        )


fig, eixos = plt.subplots(
    2,
    2,
    figsize=(11, 7)
)

plotar_ranking(
    eixos[0, 0],
    ranking_todas_orders,
    "Todos os canais + Todas as orders"
)

plotar_ranking(
    eixos[0, 1],
    ranking_orders_paid,
    "Todos os canais + Orders Paid"
)

plotar_ranking(
    eixos[1, 0],
    ranking_ecommerce_todas_orders,
    "E-commerce + Todas as orders"
)

plotar_ranking(
    eixos[1, 1],
    ranking_ecommerce_paid,
    "E-commerce + Orders Paid"
)

fig.suptitle(
    "Top 5 produtos associados ao Motor de Popa 1949",
    fontsize=13
)

plt.tight_layout()

plt.savefig(
    "q7_ranking_produtos_similares.png",
    dpi=150,
    bbox_inches="tight"
)

plt.show()