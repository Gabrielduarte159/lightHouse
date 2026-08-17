import csv
import os

from datetime import datetime
from decimal import Decimal, InvalidOperation

PASTA_ATUAL = os.path.dirname(os.path.abspath(__file__))
DIRETORIO_CSV = os.path.join(PASTA_ATUAL, "csvs")
ARQUIVO_SCHEMA = os.path.join(PASTA_ATUAL, "schema.sql")

## Regras - Definição de possíveis palavras que quando utilizadas
## pode-se inferir o tipo.

SINAIS_DE_CODIGO = {
    "cep",
    "cpf",
    "cnpj",
    "postal",
    "zip",
    "sku",
    "barcode",
    "ean",
    "ncm",
    "phone",
    "telefone",
    "document",
    "documento",
    "registration",
    "registro",
}

SUFIXOS_DE_CODIGO = (
    "_code",
    "_codigo",
    "_number",
    "_numero",
    "_key",
    "_chave",
)

## Parte 1 — Leitura estrutural

def listar_csvs(diretorio):
    arquivos = []

    for nome_arquivo in os.listdir(diretorio):
        if nome_arquivo.lower().endswith(".csv"):
            arquivos.append(nome_arquivo)

    arquivos.sort()

    return arquivos

def ler_cabecalho(caminho_csv):
    with open(
        caminho_csv,
        "r",
        encoding="utf-8-sig",
        newline="",
    ) as arquivo:
        leitor = csv.reader(arquivo)

        try:
            colunas = next(leitor)
        except StopIteration:
            raise ValueError(f"O arquivo está vazio: {caminho_csv}")

    colunas = [coluna.strip() for coluna in colunas]

    if any(coluna == "" for coluna in colunas):
        raise ValueError(f"Há coluna sem nome em: {caminho_csv}")

    if len(colunas) != len(set(colunas)):
        raise ValueError(f"Há nomes de coluna repetidos em: {caminho_csv}")

    return colunas


## Parte 2 — Inferência e revisão

def identificar_tipo(valor):
    valor = valor.strip()

    if valor == "":
        return None

    if valor.lower() in {"true", "false"}:
        return "BOOLEAN"

    if "-" in valor:
        try:
            datetime.fromisoformat(valor.replace("Z", "+00:00"))

            if len(valor) == 10:
                return "DATE"

            return "TIMESTAMP"

        except ValueError:
            pass

    try:
        int(valor)

        valor_sem_sinal = valor.lstrip("+-")

        if len(valor_sem_sinal) > 1 and valor_sem_sinal.startswith("0"):
            return "TEXT"

        return "BIGINT"

    except ValueError:
        pass

    try:
        Decimal(valor)
        return "NUMERIC"

    except InvalidOperation:
        return "TEXT"

def combinar_tipos(tipo_atual, novo_tipo):
    if novo_tipo is None:
        return tipo_atual

    if tipo_atual is None:
        return novo_tipo

    if tipo_atual == novo_tipo:
        return tipo_atual

    if {tipo_atual, novo_tipo} == {"BIGINT", "NUMERIC"}:
        return "NUMERIC"

    if {tipo_atual, novo_tipo} == {"DATE", "TIMESTAMP"}:
        return "TIMESTAMP"

    return "TEXT"

def nome_sugere_codigo(nome_coluna):
    nome = nome_coluna.lower().replace("-", "_")
    partes = set(nome.split("_"))

    if partes & SINAIS_DE_CODIGO:
        return True

    return nome.endswith(SUFIXOS_DE_CODIGO)

def analisar_csv(caminho_csv, colunas):
    tipos = [None] * len(colunas)
    tipos_observados = [set() for _ in colunas]
    exemplos = [[] for _ in colunas]

    somente_zero_um = [True] * len(colunas)
    possui_valor = [False] * len(colunas)

    with open(
        caminho_csv,
        "r",
        encoding="utf-8-sig",
        newline="",
    ) as arquivo:
        leitor = csv.reader(arquivo)
        next(leitor)

        for numero_linha, linha in enumerate(leitor, start=2):
            if len(linha) != len(colunas):
                raise ValueError(
                    f"{caminho_csv}, linha {numero_linha}: "
                    f"esperadas {len(colunas)} colunas, "
                    f"encontradas {len(linha)}."
                )

            for indice, valor in enumerate(linha):
                valor_limpo = valor.strip()

                if valor_limpo == "":
                    continue

                possui_valor[indice] = True

                if valor_limpo not in {"0", "1"}:
                    somente_zero_um[indice] = False

                novo_tipo = identificar_tipo(valor_limpo)

                tipos_observados[indice].add(novo_tipo)

                if (
                    len(exemplos[indice]) < 3
                    and valor_limpo not in exemplos[indice]
                ):
                    exemplos[indice].append(valor_limpo)

                tipos[indice] = combinar_tipos(
                    tipos[indice],
                    novo_tipo,
                )

    for indice, tipo in enumerate(tipos):
        if tipo is None:
            tipos[indice] = "TEXT"

    return {
        "tipos": tipos,
        "tipos_observados": tipos_observados,
        "exemplos": exemplos,
        "somente_zero_um": somente_zero_um,
        "possui_valor": possui_valor,
    }

def perguntar_opcao(pergunta, opcoes, padrao):
    while True:
        resposta = input(pergunta).strip().upper()

        if resposta == "":
            return padrao

        if resposta in opcoes:
            return resposta

        print(f"Opção inválida. Use: {', '.join(opcoes)}")

def revisar_ambiguidades(nome_tabela, colunas, analise):
    tipos = analise["tipos"]
    exemplos = analise["exemplos"]
    somente_zero_um = analise["somente_zero_um"]
    possui_valor = analise["possui_valor"]

    revisoes = 0

    for indice, nome_coluna in enumerate(colunas):
        if not possui_valor[indice]:
            continue

        tipo_atual = tipos[indice]

        if tipo_atual == "BIGINT" and somente_zero_um[indice]:
            print()
            print(f"REVISÃO NECESSÁRIA: {nome_tabela}.{nome_coluna}")
            print(f"Exemplos: {', '.join(exemplos[indice])}")
            print("Os valores podem representar números ou booleanos.")

            escolha = perguntar_opcao(
                "[N] Número / [B] Booleano / Enter = Número: ",
                {"N", "B"},
                "N",
            )

            if escolha == "B":
                tipos[indice] = "BOOLEAN"

            revisoes += 1
            continue

        if (
            tipo_atual in {"BIGINT", "NUMERIC"}
            and nome_sugere_codigo(nome_coluna)
        ):
            print()
            print(f"REVISÃO NECESSÁRIA: {nome_tabela}.{nome_coluna}")
            print(f"Exemplos: {', '.join(exemplos[indice])}")
            print(
                f"Os valores são compatíveis com {tipo_atual}, "
                "mas o nome da coluna pode indicar um código."
            )

            escolha = perguntar_opcao(
                "[N] Manter número / [I] Identificador (TEXT) "
                "/ Enter = manter número: ",
                {"N", "I"},
                "N",
            )

            if escolha == "I":
                tipos[indice] = "TEXT"

            revisoes += 1

    return revisoes

def coletar_inconsistencias(nome_tabela, colunas, analise):
    inconsistencias = []

    for indice, observados in enumerate(
        analise["tipos_observados"]
    ):
        if len(observados) <= 1:
            continue

        inconsistencias.append({
            "tabela": nome_tabela,
            "coluna": colunas[indice],
            "tipos_observados": sorted(observados),
            "tipo_final": analise["tipos"][indice],
        })

    return inconsistencias

## Parte 3 — Construção do schema

def citar_identificador(nome):
    return '"' + nome.replace('"', '""') + '"'

def criar_create_table(nome_tabela, colunas, tipos):
    definicoes = []

    for coluna, tipo in zip(colunas, tipos):
        definicoes.append(
            f"    {citar_identificador(coluna)} {tipo}"
        )

    return (
        f"CREATE TABLE {citar_identificador(nome_tabela)} (\n"
        + ",\n".join(definicoes)
        + "\n);"
    )

## Parte 4 — Execução

def gerar_schema():
    arquivos_csv = listar_csvs(DIRETORIO_CSV)

    if not arquivos_csv:
        raise FileNotFoundError(
            f"Nenhum CSV encontrado em: {DIRETORIO_CSV}"
        )

    comandos_sql = []
    inconsistencias = []

    total_colunas = 0
    total_revisoes = 0

    for nome_arquivo in arquivos_csv:
        nome_tabela = os.path.splitext(nome_arquivo)[0]
        caminho_csv = os.path.join(DIRETORIO_CSV, nome_arquivo)

        colunas = ler_cabecalho(caminho_csv)
        total_colunas += len(colunas)

        analise = analisar_csv(caminho_csv, colunas)

        inconsistencias.extend(
            coletar_inconsistencias(
                nome_tabela,
                colunas,
                analise,
            )
        )

        total_revisoes += revisar_ambiguidades(
            nome_tabela,
            colunas,
            analise,
        )

        comando = criar_create_table(
            nome_tabela,
            colunas,
            analise["tipos"],
        )

        comandos_sql.append(comando)

    with open(
        ARQUIVO_SCHEMA,
        "w",
        encoding="utf-8",
    ) as arquivo:
        arquivo.write("\n\n".join(comandos_sql))
        arquivo.write("\n")

    print()
    print("=" * 60)
    print("PROCESSAMENTO CONCLUÍDO")
    print()
    print(f"Tabelas processadas:        {len(arquivos_csv)}")
    print(f"Colunas analisadas:         {total_colunas}")
    print(f"Revisões humanas:           {total_revisoes}")
    print(f"Inconsistências de tipo:    {len(inconsistencias)}")

    if inconsistencias:
        print()
        print("INCONSISTÊNCIAS DE TIPO")

        grupos = {}

        for item in inconsistencias:
            chave = (
                tuple(item["tipos_observados"]),
                item["tipo_final"],
            )

            if chave not in grupos:
                grupos[chave] = []

            grupos[chave].append(
                f"{item['tabela']}.{item['coluna']}"
            )

        for (tipos_observados, tipo_final), colunas in grupos.items():
            tipos = ", ".join(tipos_observados)
            nomes = " // ".join(
                f"[{coluna}]"
                for coluna in colunas
            )

            print()
            print(nomes)
            print(f"Tipos observados: {tipos}")
            print(f"Tipo usado no schema: {tipo_final}")
            print(
                f"Aviso: essas colunas foram definidas como "
                f"{tipo_final} para preservar os valores encontrados "
                "sem quebrar a carga."
            )
            print(
                "Revise essas colunas na etapa de tratamento "
                "antes de operações que dependam de um tipo "
                "mais específico."
            )

    print()
    print("Arquivo gerado:")
    print(ARQUIVO_SCHEMA)
    print("=" * 60)

if __name__ == "__main__":
    gerar_schema()
