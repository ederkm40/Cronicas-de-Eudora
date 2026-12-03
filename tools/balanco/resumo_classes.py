#!/usr/bin/env python3
"""Junta as linhas "DADOS_CLASSE {json}" de uma ou mais saídas de
tests/balance_simulation.gd --modo=classes e imprime tabelas em Markdown:
por classe, por subclasse e por bioma, com os alertas de equilíbrio.

Uso: python3 tools/balanco/resumo_classes.py saida1.txt saida2.txt ...

Alertas (instrumento técnico, não prova de equilíbrio humano):
- classe forte: DPS médio acima de 1,5x a mediana das classes;
- classe fraca: DPS abaixo de 0,6x a mediana ou sobrevivência abaixo de 50%;
- subclasse sem impacto: DPS e parte da habilidade a menos de 10% das irmãs.
"""
import json
import statistics
import sys
from collections import defaultdict

PREFIX = "DADOS_CLASSE "


def ler(caminhos):
    linhas = []
    for caminho in caminhos:
        with open(caminho, encoding="utf-8", errors="replace") as f:
            for linha in f:
                if linha.startswith(PREFIX):
                    linhas.append(json.loads(linha[len(PREFIX):]))
    return linhas


def media(lista, chave):
    return sum(float(r[chave]) for r in lista) / max(1, len(lista))


def agrupar(linhas, chave):
    grupos = defaultdict(list)
    for r in linhas:
        grupos[r[chave] or "(sem subclasse)"].append(r)
    return grupos


def resumo(lista):
    total = sum(max(1.0, float(r["dano_total"])) for r in lista)
    return {
        "n": len(lista),
        "tempo": media(lista, "tempo"),
        "vivo": 100.0 * sum(1 for r in lista if r["resultado"] != "derrota") / len(lista),
        "nivel": media(lista, "nivel"),
        "abates": media(lista, "abates"),
        "dps": media(lista, "dps"),
        "hab": 100.0 * sum(r["dano_habilidade"] + r["dano_efeitos"] for r in lista) / total,
        "invoc": 100.0 * sum(r["dano_invocacoes"] for r in lista) / total,
        "usos": media(lista, "habilidade_usos"),
        "reacoes": media(lista, "reacoes"),
        "baus": media(lista, "baus"),
        "elite": media(lista, "baus_elite"),
        "sinergias": media([{"s": len(r["sinergias"])} for r in lista], "s"),
        "recebido": media(lista, "dano_recebido"),
    }


def tabela(titulo, grupos):
    print(f"\n### {titulo}\n")
    print(
        "| | n | Tempo médio | Vivos | Nível | Abates | DPS | Habilidade | Invocações"
        " | Usos da habilidade | Reações | Baús (elite) | Sinergias | Dano recebido |"
    )
    print("|---|" + "---|" * 14)
    for nome in sorted(grupos):
        s = resumo(grupos[nome])
        minutos = f"{int(s['tempo'] // 60):02d}:{int(s['tempo'] % 60):02d}"
        print(
            f"| {nome} | {s['n']} | {minutos} | {s['vivo']:.0f}% | {s['nivel']:.1f}"
            f" | {s['abates']:.0f} | {s['dps']:.0f} | {s['hab']:.0f}% | {s['invoc']:.0f}%"
            f" | {s['usos']:.1f} | {s['reacoes']:.0f} | {s['baus']:.1f} ({s['elite']:.1f})"
            f" | {s['sinergias']:.1f} | {s['recebido']:.0f} |"
        )


def alertas(linhas):
    por_classe = {k: resumo(v) for k, v in agrupar(linhas, "classe").items()}
    mediana = statistics.median(s["dps"] for s in por_classe.values())
    saida = []
    for nome, s in sorted(por_classe.items()):
        if s["dps"] > 1.5 * mediana:
            saida.append(f"- **{nome}: forte demais** (DPS {s['dps']:.0f}, mediana {mediana:.0f})")
        if s["dps"] < 0.6 * mediana:
            saida.append(f"- **{nome}: fraca** (DPS {s['dps']:.0f}, mediana {mediana:.0f})")
        if s["vivo"] < 50:
            saida.append(f"- **{nome}: sobrevive pouco** ({s['vivo']:.0f}% chegam ao limite)")
    por_sub = agrupar([r for r in linhas if r["subclasse"]], "subclasse")
    classes = agrupar([r for r in linhas if r["subclasse"]], "classe")
    for classe, lista in classes.items():
        subs = {k: resumo(v) for k, v in agrupar(lista, "subclasse").items()}
        if len(subs) < 2:
            continue
        for nome, s in subs.items():
            irmas = [o for k, o in subs.items() if k != nome]
            dps = statistics.mean(o["dps"] for o in irmas)
            hab = statistics.mean(o["hab"] for o in irmas)
            if abs(s["dps"] - dps) < 0.1 * dps and abs(s["hab"] - hab) < 10:
                saida.append(f"- {nome} ({classe}): pouca diferença das irmãs (DPS e habilidade)")
    del por_sub
    print("\n### Alertas\n")
    print("\n".join(saida) if saida else "- nenhum")


def main():
    linhas = ler(sys.argv[1:])
    if not linhas:
        print("Nenhuma linha DADOS_CLASSE encontrada.")
        return 1
    print(f"Partidas: {len(linhas)}")
    tabela("Por classe", agrupar(linhas, "classe"))
    tabela("Por subclasse", agrupar(linhas, "subclasse"))
    tabela("Por bioma", agrupar(linhas, "bioma"))
    alertas(linhas)
    return 0


if __name__ == "__main__":
    sys.exit(main())
