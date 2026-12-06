#!/usr/bin/env python3
"""Resume as medições dos cenários de estresse (0.12-alpha) numa tabela em Markdown.

Lê <pasta>/<cenario>.json (gravados por tools/desempenho/medir_cenarios.sh) e mostra, por
cenário: FPS (médio, mínimo, 1% mais lentos), tempos de quadro (P50, P95, P99), entidades,
projéteis, efeitos, os sistemas que mais gastam, nós criados e removidos, memória e, no
cenário de recuperação, o tempo de volta e as sobras.

Com --antes <pasta>, compara cada cenário com a outra medição. A regra de comparação de tempos
é a do comparar_desempenho.py (classificar_tempo): diferença dentro do ruído medido ou
ambiente diferente = INCONCLUSIVO; só conta como melhora ou piora o que passa do ruído.

Uso:
  python3 tools/desempenho/resumir_cenarios.py <pasta> [--antes <pasta>] [--saida resumo.md]
"""

import argparse
import glob
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from comparar_desempenho import classificar_tempo, mesmo_ambiente  # noqa: E402

ORDEM = ("normal", "carga_elevada", "extremo", "prolongado", "recuperacao",
         "lacaios_e_inimigos", "efeitos_e_reacoes", "padrao")


def carregar(pasta: str) -> dict:
    dados = {}
    for caminho in sorted(glob.glob(os.path.join(pasta, "*.json"))):
        with open(caminho, encoding="utf-8") as f:
            texto = f.read().strip()
        if not texto:
            continue
        relatorio = json.loads(texto)
        if isinstance(relatorio, dict) and "resultado" in relatorio and "cenario" in relatorio:
            dados[relatorio["cenario"].get("id", os.path.basename(caminho)[:-5])] = relatorio
    return dados


def media_janelas(relatorio: dict, *caminho) -> float:
    valores = []
    for janela in relatorio.get("janelas", []):
        v = janela
        for chave in caminho:
            v = v.get(chave, {}) if isinstance(v, dict) else {}
        if isinstance(v, (int, float)):
            valores.append(float(v))
    return sum(valores) / len(valores) if valores else 0.0


def sistemas(relatorio: dict) -> dict:
    """Média entre janelas do tempo médio (ms por quadro) de cada sistema."""
    nomes = set()
    for janela in relatorio.get("janelas", []):
        nomes |= set(janela.get("sistemas_ms", {}))
    return {n: media_janelas(relatorio, "sistemas_ms", n, "media") for n in nomes}


def principais(relatorio: dict, quantos: int = 4) -> str:
    lista = sorted(((v, k) for k, v in sistemas(relatorio).items() if "." not in k), reverse=True)
    return ", ".join(f"{k} {v:.2f}" for v, k in lista[:quantos])


def linha_tabela(cid: str, r: dict) -> str:
    res = r["resultado"]
    fps_min = min((j.get("fps_min", 0.0) for j in r.get("janelas", [])), default=0.0)
    criados = sum(j.get("nos_criados", 0) for j in r.get("janelas", []))
    removidos = sum(j.get("nos_removidos", 0) for j in r.get("janelas", []))
    mem = r.get("memoria", {}).get("estatica_mb")
    projeteis = media_janelas(r, "projeteis", "p50")
    return (f"| {r['cenario'].get('nome', cid)} | {res['fps_medio']:.1f} | {fps_min:.1f} | "
            f"{res['fps_1pct_baixo']:.1f} | {res['quadro_ms_p50']:.1f} | {res['quadro_ms_p95']:.1f} | "
            f"{res['quadro_ms_p99']:.1f} | {res['inimigos_mediana']:.0f} | {res['lacaios_mediana']:.0f} | "
            f"{res['entidades_mediana']:.0f} | {projeteis:.0f} | {res['efeitos_mediana']:.0f} | "
            f"{res['draw_calls_mediana']:.0f} | {criados}/{removidos} | "
            f"{'—' if mem is None else f'{mem:.0f}'} | {'sim' if res['estavel'] else 'NÃO'} "
            f"({res['cv_quadro']:.1%}) |")


def secao_recuperacao(r: dict) -> list:
    rec = r.get("recuperacao")
    if not rec:
        return []
    linhas = ["", "### Recuperação", ""]
    voltou = f"{rec['voltou_s']:.2f} s" if rec.get("voltou") else "NÃO voltou no tempo limite"
    linhas.append(f"- Inimigos mortos de uma vez: {rec.get('inimigos_mortos')} "
                  f"(a matança levou {rec.get('matanca_ms')} ms de CPU).")
    linhas.append(f"- Volta ao normal (mediana de 30 quadros até {rec.get('limite_ms', '—')} ms): {voltou}.")
    if "pior_quadro_ms" in rec:
        linhas.append(f"- Pior quadro depois da matança: {rec['pior_quadro_ms']:.1f} ms. "
                      f"Quadro P50: calmo {rec['calmo_quadro_ms_p50']:.1f} ms, depois "
                      f"{rec['depois_quadro_ms_p50']:.1f} ms.")
        linhas.append(f"- Sobras em relação ao calmo: {rec['sobra_nos']:+d} nós, "
                      f"{rec['sobra_objetos']:+d} objetos.")
        antes, depois = rec.get("entidades_calmo", {}), rec.get("entidades_depois", {})
        dif = {k: depois.get(k, 0) - antes.get(k, 0) for k in depois
               if k not in ("total", "efeitos", "projeteis") and depois.get(k, 0) != antes.get(k, 0)}
        linhas.append("- Entidades que mudaram: " + (", ".join(f"{k} {v:+d}" for k, v in dif.items()) or "nenhuma") + ".")
    return linhas


def comparar(antes: dict, depois: dict) -> list:
    linhas = ["", "## Antes e depois", "",
              "| Cenário | Métrica | Antes | Depois | Variação | Classificação |",
              "|---|---|---|---|---|---|"]
    for cid in [c for c in ORDEM if c in antes and c in depois]:
        a, d = antes[cid], depois[cid]
        comparavel = mesmo_ambiente(a["ambiente"], d["ambiente"])
        for metrica, maior_e_pior in (("quadro_ms_medio", True), ("quadro_ms_p95", True),
                                      ("fps_medio", False)):
            item = classificar_tempo(a["resultado"], d["resultado"], metrica, maior_e_pior, comparavel)
            linhas.append(f"| {cid} | {metrica} | {a['resultado'][metrica]:.2f} | "
                          f"{d['resultado'][metrica]:.2f} | {item['variacao']:+.1%} | {item['nivel']} "
                          f"({item['motivo']}) |")
        sa, sd = sistemas(a), sistemas(d)
        for nome in sorted(set(sa) | set(sd)):
            if max(sa.get(nome, 0), sd.get(nome, 0)) < 0.3:
                continue
            va, vd = sa.get(nome, 0.0), sd.get(nome, 0.0)
            var = (vd - va) / va if va else 0.0
            linhas.append(f"| {cid} | sistema {nome} (ms/quadro) | {va:.2f} | {vd:.2f} | {var:+.1%} | — |")
    return linhas


def resumo(pasta: str, antes_pasta: str = "") -> str:
    dados = carregar(pasta)
    if not dados:
        raise SystemExit(f"Nenhuma medição de cenário em {pasta}")
    exemplo = next(iter(dados.values()))
    amb = exemplo["ambiente"]
    linhas = ["# Cenários de estresse", "",
              f"Ambiente: {amb.get('plataforma')} · {amb.get('build')} · {amb.get('renderizador')} · "
              f"{amb.get('placa')} · janela {'×'.join(str(v) for v in amb.get('janela', []))} · "
              f"CPU {amb.get('cpu', '—')} ({amb.get('processadores', '—')} núcleos) · Godot {amb.get('godot')}.",
              "", "Tempos em ms. Memória: estática do motor (só no build de desenvolvimento).", "",
              "| Cenário | FPS médio | FPS mín. | FPS 1% | P50 | P95 | P99 | Inimigos | Lacaios | Entidades "
              "| Projéteis | Efeitos | Draw calls | Nós criados/removidos | Memória (MB) | Estável (CV) |",
              "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for cid in [c for c in ORDEM if c in dados] + [c for c in dados if c not in ORDEM]:
        linhas.append(linha_tabela(cid, dados[cid]))
    linhas += ["", "## Sistemas que mais gastam (ms por quadro, média)", ""]
    for cid in [c for c in ORDEM if c in dados]:
        linhas.append(f"- **{dados[cid]['cenario'].get('nome', cid)}:** {principais(dados[cid])}")
    for cid in [c for c in ORDEM if c in dados]:
        linhas += secao_recuperacao(dados[cid])
    if antes_pasta:
        linhas += comparar(carregar(antes_pasta), dados)
    return "\n".join(linhas) + "\n"


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pasta")
    parser.add_argument("--antes", default="")
    parser.add_argument("--saida")
    args = parser.parse_args(argv)
    texto = resumo(args.pasta, args.antes)
    print(texto)
    if args.saida:
        with open(args.saida, "w", encoding="utf-8") as f:
            f.write(texto)
    return 0


if __name__ == "__main__":
    sys.exit(main())
