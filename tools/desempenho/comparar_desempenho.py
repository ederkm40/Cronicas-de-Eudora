#!/usr/bin/env python3
"""Compara uma medição de desempenho com a linha de base (0.11-alpha).

A medição vem da cena de estresse (scenes/benchmark.tscn): um JSON por formato de tela
(computador, celular-retrato, celular-paisagem), gravado pelo teste de navegador
(tools/e2e/testes/desempenho.spec.js) ou por tools/desempenho/medir_local.sh.

Regras (as mesmas para todos os formatos):
- Cenário: se a horda medida ficou abaixo de 90% do alvo, a medição não vale (ERRO).
- Métricas de contagem (draw calls, objetos desenhados): pouco dependem da máquina.
  Draw calls: acima de +10% da linha de base é AVISO; acima de +25% é FALHA. Objetos
  desenhados variam com o enquadramento da câmera: AVISO acima de +25%, FALHA acima de +60%.
- Métricas de tempo (tempo de quadro médio e P95, FPS médio): dependem da máquina.
  Piora acima de 25% é AVISO. Piora acima de 50% só é FALHA quando as duas medições são
  estáveis (variação entre janelas até 15%) e foram feitas no mesmo ambiente (mesma placa,
  renderizador, tipo de build, navegador ou não, e mesmo tamanho de tela). Fora disso fica
  como AVISO "não comparável": uma medição instável nunca é tratada como definitiva.

Uso:
  python3 tools/desempenho/comparar_desempenho.py --base <linha_de_base.json> --medicao <pasta>
      [--relatorio <saida.md>] [--json <saida.json>]
  python3 tools/desempenho/comparar_desempenho.py --criar-linha-de-base <pasta> --saida <arquivo>
      [--origem "texto"]
Código de saída: 0 aprovado (com ou sem avisos), 1 falha.
"""

import argparse
import glob
import json
import os
import sys

PERFIS = ("computador", "celular-retrato", "celular-paisagem")
LIMITE_CENARIO = 0.9
CONTAGEM = {  # métrica -> (aviso, falha), aumento relativo
    "draw_calls_mediana": (0.10, 0.25),
    "objetos_mediana": (0.25, 0.60),  # varia com o que a câmera enquadra: limites largos
}
TEMPO = {  # métrica -> True se "maior é pior"
    "quadro_ms_medio": True,
    "quadro_ms_p95": True,
    "fps_medio": False,
}
TEMPO_AVISO = 0.25
TEMPO_FALHA = 0.50
CHAVES_AMBIENTE = ("placa", "renderizador", "build", "web", "janela")


def carregar_medicao(pasta: str) -> dict:
    """Lê <pasta>/<perfil>.json. Perfis ausentes ficam de fora.

    Só conta como medição o JSON que tem "resultado": a pasta também pode guardar a linha de
    base proposta e a comparação (o CI grava tudo na mesma pasta do artefato)."""
    medicao = {}
    for caminho in sorted(glob.glob(os.path.join(pasta, "*.json"))):
        perfil = os.path.splitext(os.path.basename(caminho))[0]
        with open(caminho, encoding="utf-8") as f:
            texto = f.read().strip()
        if not texto:
            continue
        dados = json.loads(texto)
        if isinstance(dados, dict) and "resultado" in dados:
            medicao[perfil] = dados
    return medicao


def resumo_perfil(dados: dict) -> dict:
    """O que a linha de base guarda de cada formato."""
    return {
        "resultado": dados["resultado"],
        "ambiente": {k: dados["ambiente"].get(k) for k in CHAVES_AMBIENTE + ("godot", "area_logica")},
        "cenario": dados["cenario"],
        "memoria": dados.get("memoria", {}),
    }


def criar_linha_de_base(pasta: str, origem: str) -> dict:
    medicao = carregar_medicao(pasta)
    if not medicao:
        raise SystemExit(f"Nenhuma medição em {pasta}")
    return {
        "versao": 1,
        "origem": origem,
        "regras": {
            "contagem": CONTAGEM,
            "tempo_aviso": TEMPO_AVISO,
            "tempo_falha": TEMPO_FALHA,
            "cenario_minimo": LIMITE_CENARIO,
        },
        "perfis": {perfil: resumo_perfil(d) for perfil, d in medicao.items()},
    }


def mesmo_ambiente(a: dict, b: dict) -> bool:
    return all(a.get(k) == b.get(k) for k in CHAVES_AMBIENTE)


def variacao(atual: float, base: float, maior_e_pior: bool = True) -> float:
    """Piora relativa (positiva = pior)."""
    if not base:
        return 0.0
    if maior_e_pior:
        return (atual - base) / base
    return (base - atual) / base


def comparar(base: dict, medicao: dict) -> dict:
    itens = []  # {perfil, metrica, base, atual, variacao, nivel, motivo}
    falhas = avisos = 0

    def registrar(perfil, metrica, b, a, var, nivel, motivo):
        nonlocal falhas, avisos
        falhas += nivel == "FALHA"
        avisos += nivel == "AVISO"
        itens.append({"perfil": perfil, "metrica": metrica, "base": b, "atual": a,
                      "variacao": round(var, 4) if var is not None else None,
                      "nivel": nivel, "motivo": motivo})

    for perfil in sorted(set(base.get("perfis", {})) | set(medicao)):
        if perfil not in medicao:
            registrar(perfil, "medição", None, None, None, "FALHA", "formato não medido")
            continue
        atual = medicao[perfil]
        res = atual["resultado"]
        alvo = atual["cenario"]["horda_alvo"]
        if res["inimigos_mediana"] < alvo * LIMITE_CENARIO:
            registrar(perfil, "inimigos_mediana", alvo, res["inimigos_mediana"], None, "FALHA",
                      f"horda abaixo de {LIMITE_CENARIO:.0%} do alvo: a medição não vale")
        if perfil not in base.get("perfis", {}):
            registrar(perfil, "linha de base", None, None, None, "AVISO", "formato sem linha de base")
            continue
        ref = base["perfis"][perfil]
        for metrica, (lim_aviso, lim_falha) in CONTAGEM.items():
            b, a = ref["resultado"][metrica], res[metrica]
            var = variacao(a, b)
            nivel = "FALHA" if var > lim_falha else "AVISO" if var > lim_aviso else "OK"
            registrar(perfil, metrica, b, a, var, nivel,
                      f"limites +{lim_aviso:.0%} (aviso) e +{lim_falha:.0%} (falha)")
        estavel = bool(res.get("estavel")) and bool(ref["resultado"].get("estavel"))
        comparavel = mesmo_ambiente(ref["ambiente"], atual["ambiente"])
        for metrica, maior_e_pior in TEMPO.items():
            b, a = ref["resultado"][metrica], res[metrica]
            var = variacao(a, b, maior_e_pior)
            if var > TEMPO_FALHA and estavel and comparavel:
                nivel, motivo = "FALHA", f"piora acima de {TEMPO_FALHA:.0%} (estável, mesmo ambiente)"
            elif var > TEMPO_AVISO:
                nivel = "AVISO"
                if not comparavel:
                    motivo = "piora, mas ambiente diferente: não comparável"
                elif not estavel:
                    motivo = "piora, mas medição instável: não é definitiva"
                else:
                    motivo = f"piora acima de {TEMPO_AVISO:.0%}"
            else:
                nivel, motivo = "OK", ""
            registrar(perfil, metrica, b, a, var, nivel, motivo)
        if not res.get("estavel"):
            registrar(perfil, "estabilidade", None, res.get("cv_quadro"), None, "AVISO",
                      "variação entre janelas acima de 15%: tempos não são definitivos")
        if not comparavel:
            registrar(perfil, "ambiente", None, None, None, "AVISO",
                      "ambiente diferente da linha de base: tempos só como referência")
    return {"aprovado": falhas == 0, "falhas": falhas, "avisos": avisos, "itens": itens}


def formatar(valor) -> str:
    if valor is None:
        return "—"
    if isinstance(valor, float):
        return f"{valor:.2f}"
    return str(valor)


def relatorio_markdown(comparacao: dict, medicao: dict) -> str:
    linhas = ["# Desempenho: comparação com a linha de base", ""]
    situacao = "APROVADO" if comparacao["aprovado"] else "FALHOU"
    linhas.append(f"**{situacao}**: {comparacao['falhas']} falha(s), {comparacao['avisos']} aviso(s).")
    linhas += ["", "## Medição", "",
               "| Formato | Tela | FPS médio | 1% mais lentos (FPS) | Quadro médio (ms) | P95 (ms) | P99 (ms) "
               "| Draw calls | Inimigos | Lacaios | Entidades | Efeitos | Estável (CV) |",
               "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for perfil in PERFIS + tuple(p for p in sorted(medicao) if p not in PERFIS):
        if perfil not in medicao:
            continue
        r = medicao[perfil]["resultado"]
        tela = "×".join(str(v) for v in medicao[perfil]["ambiente"].get("janela", []))
        linhas.append(
            f"| {perfil} | {tela} | {r['fps_medio']:.1f} | {r['fps_1pct_baixo']:.1f} | "
            f"{r['quadro_ms_medio']:.1f} | {r['quadro_ms_p95']:.1f} | {r['quadro_ms_p99']:.1f} | "
            f"{r['draw_calls_mediana']:.0f} | {r['inimigos_mediana']:.0f} | {r['lacaios_mediana']:.0f} | "
            f"{r['entidades_mediana']:.0f} | {r['efeitos_mediana']:.0f} | "
            f"{'sim' if r['estavel'] else 'NÃO'} ({r['cv_quadro']:.1%}) |")
    linhas += ["", "## Comparação", "", "| Formato | Métrica | Base | Atual | Variação | Nível | Observação |",
               "|---|---|---|---|---|---|---|"]
    for item in comparacao["itens"]:
        var = "—" if item["variacao"] is None else f"{item['variacao']:+.1%}"
        linhas.append(f"| {item['perfil']} | {item['metrica']} | {formatar(item['base'])} | "
                      f"{formatar(item['atual'])} | {var} | {item['nivel']} | {item['motivo']} |")
    return "\n".join(linhas) + "\n"


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--base")
    parser.add_argument("--medicao")
    parser.add_argument("--relatorio")
    parser.add_argument("--json")
    parser.add_argument("--criar-linha-de-base")
    parser.add_argument("--saida")
    parser.add_argument("--origem", default="")
    args = parser.parse_args(argv)
    if args.criar_linha_de_base:
        if not args.saida:
            parser.error("--criar-linha-de-base precisa de --saida")
        dados = criar_linha_de_base(args.criar_linha_de_base, args.origem)
        with open(args.saida, "w", encoding="utf-8") as f:
            json.dump(dados, f, ensure_ascii=False, indent=1)
            f.write("\n")
        print(f"Linha de base gravada em {args.saida} ({len(dados['perfis'])} formato(s)).")
        return 0
    if not args.base or not args.medicao:
        parser.error("use --base e --medicao (ou --criar-linha-de-base)")
    with open(args.base, encoding="utf-8") as f:
        base = json.load(f)
    medicao = carregar_medicao(args.medicao)
    comparacao = comparar(base, medicao)
    texto = relatorio_markdown(comparacao, medicao)
    print(texto)
    if args.relatorio:
        with open(args.relatorio, "w", encoding="utf-8") as f:
            f.write(texto)
    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump({"comparacao": comparacao, "medicao": medicao}, f, ensure_ascii=False, indent=1)
    return 0 if comparacao["aprovado"] else 1


if __name__ == "__main__":
    sys.exit(main())
