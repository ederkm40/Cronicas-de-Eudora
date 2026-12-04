#!/usr/bin/env python3
"""Gera as páginas de catálogo da expansão a partir dos dados do jogo (data/*.json).

Só usa a biblioteca padrão. As páginas geradas dizem no topo que vêm deste script, e o CI
confere que estão em dia com os dados (--verificar). Assim a Wiki e o catálogo técnico nunca
mostram números diferentes dos que o jogo usa.

Uso:
  python3 tools/catalogo/gerar_catalogos.py             # escreve as páginas
  python3 tools/catalogo/gerar_catalogos.py --verificar # sai com 1 se alguma estiver desatualizada

Saídas:
  wiki-src/<categoria>/<pagina>.md   páginas da Wiki (estado TESTADO: cada item tem teste automático)
  docs/design/catalogos/40-expansao-dados.md   catálogo técnico completo
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DADOS = RAIZ / "data"
VERSAO = "0.5-alpha"
VERSAO_NOVA = "0.6-alpha"
VERSAO_07 = "0.7-alpha"
# Ids novos da 0.7-alpha (vertical slice): marcados como {PUBLICADO} após deploy oficial.
NOVOS_07 = {"convergencia", "grimorio_ressonante", "lirio_do_brejo"}
MARCA_07 = " ({PUBLICADO}, 0.7-alpha)"
VERSAO_08 = "0.8-alpha"
# Ids novos da 0.8-alpha (publicada: merge a427fdd, deploy verificado pelo workflow).
NOVOS_08 = {"coracao_de_geada", "brasa_eterna", "cristais_de_geada", "nucleos_de_cinza"}
MARCA_08 = " ({PUBLICADO}, 0.8-alpha)"
VERSAO_09 = "0.9-alpha"
# Ids novos da 0.9-alpha ("A Arte dos Mortos"): {TESTADO} e "só na prévia" até o merge e o
# deploy oficial; depois, trocar a marca para {PUBLICADO} (como MARCA_08).
NOVOS_09 = {
    "adaga_ritual", "aljava_ossea", "altar_profano", "anel_do_sacrificio", "automato_de_cobre",
    "banquete_profano", "bioma_necropole", "bobina_de_cobre", "cacador_de_ossos",
    "cajado_do_ossario", "carcacas_volateis", "carniceiro_tumular", "ceifa_de_almas",
    "ceifador_eterno", "chuva_de_virotes", "cinza_de_pira", "colheita_negra", "conclave_gelido",
    "coro_do_inverno", "coroa_do_lich", "coroa_sem_rei", "correntes_tumulares", "cortejo",
    "coveiro_profano", "cripta_de_ossos", "de_comando", "dobre_final", "dominio_dos_mortos",
    "drenador_de_almas", "elo_tumular", "estandarte_da_legiao", "estandarte_dos_mortos",
    "exercito", "falange_de_lapides", "farol_dos_mortos", "foice_do_ceifador", "foice_sombria",
    "frasco_de_peste", "funeral_em_cadeia", "general_dos_mortos", "grilhoes_do_alem",
    "grimorio_espectral", "jaula_do_carnical", "lacaio", "lamento_espectral", "lanterna_de_almas",
    "lanterna_do_coveiro", "legiao_da_cripta", "legiao_eterna", "marcha_funebre",
    "mare_de_almas", "mausoleu_vivo", "mestre_das_maldicoes", "mortalha_do_ossario",
    "necropole", "oficina_viva", "ossario", "osseo", "ossos_reforcados", "pedra_tumular",
    "procissao_ardente", "reanimar", "rei_sem_tumulo", "relicario_das_almas", "restos",
    "ruptura_de_restos", "sacrificio", "sacrificio_profano", "sigilo_da_maldicao",
    "silencio_na_necropole", "sineiro", "sino_dos_mortos", "sino_rachado",
    "tempestade_de_ossos", "vela_errante", "sinos_funebres",
}
MARCA_09 = " ({TESTADO}, 0.9-alpha, só na prévia)"
AVISO = (
    "<!-- Gerado por tools/catalogo/gerar_catalogos.py a partir de data/*.json. "
    "Não edite à mão: mude os dados e rode o script. -->"
)

ROTULOS = {
    "dano": "dano",
    "area": "área",
    "cadencia": "cadência",
    "duracao": "duração",
    "projeteis": "projéteis",
    "perfuracao": "perfuração",
    "critico": "chance de crítico",
    "dano_critico": "dano crítico",
    "vida_max": "vida máxima",
    "armadura": "armadura",
    "reducao_dano": "redução de dano",
    "regeneracao": "regeneração (vida/s)",
    "roubo_vida": "roubo de vida",
    "escudo": "escudo",
    "esquiva_chance": "chance de esquiva",
    "velocidade": "velocidade",
    "sorte": "sorte",
    "ima": "alcance do ímã",
    "xp": "experiência",
    "potencia_estado": "potência dos estados",
    "reacao": "dano das reações",
    "invocacoes": "invocações",
    "espinhos": "espinhos (dano)",
    "resistencia_elemental": "resistência elemental",
    "ecos": "Ecos",
    "dano_lacaio": "dano dos lacaios",
    "vida_lacaio": "vida dos lacaios",
    "velocidade_lacaio": "velocidade dos lacaios",
    "fragmentos": "fragmentos de alma ganhos",
}
# Atributos somados em pontos (os demais são frações: 0,1 = 10%).
PONTOS = {"armadura", "regeneracao", "escudo", "espinhos", "invocacoes", "projeteis", "perfuracao"}
ATRIBUTOS_ARMA = {
    "dano": "dano",
    "intervalo": "intervalo (s)",
    "quantidade": "quantidade",
    "velocidade": "velocidade",
    "alcance": "alcance (m)",
    "perfuracao": "perfuração",
    "espalhamento": "espalhamento (graus)",
    "raio_explosao": "raio da explosão (m)",
    "teleguiado": "teleguiado",
    "raio": "raio (m)",
    "duracao": "duração (s)",
    "giro": "giro (rad/s)",
    "golpes": "golpes",
    "angulo": "ângulo (graus)",
    "largura": "largura (m)",
    "saltos": "saltos",
    "atraso": "atraso (s)",
    "alvo": "alvo",
    "recarga": "recarga (s)",
    "recarga_acerto": "recarga por alvo (s)",
    "escudo": "escudo",
    "reducao": "redução de dano",
    "empurrao": "empurrão",
    "bonus_dano": "bônus de dano",
    "bonus_velocidade": "bônus de velocidade",
    "cadencia": "cadência",
    "vida": "vida",
    "custo": "custo (fragmentos)",
    "cura": "cura (fração da vida)",
}
ESTADO_WIKI = "PUBLICADO"


def ler(nome: str) -> dict:
    return json.loads((DADOS / f"{nome}.json").read_text(encoding="utf-8"))


def num(valor: float, casas: int = 2) -> str:
    if isinstance(valor, bool):
        return "sim" if valor else "não"
    if float(valor).is_integer():
        return str(int(valor))
    texto = f"{valor:.{casas}f}".rstrip("0").rstrip(".")
    return texto.replace(".", ",")


def pct(valor: float) -> str:
    sinal = "+" if valor > 0 else ""
    return f"{sinal}{num(valor * 100, 1)}%"


def marca(ident: str) -> str:
    """Marca de versão para conteúdo novo: 0.7 e 0.8 publicadas; 0.9 só na prévia."""
    if ident in NOVOS_09:
        return MARCA_09
    if ident in NOVOS_08:
        return MARCA_08
    if ident in NOVOS_07:
        return MARCA_07
    return ""


def nm(x: dict) -> str:
    return x["nome"] + marca(x["id"])


REGRAS_LACAIOS = {
    "elemento": "os lacaios causam dano de {elemento}",
    "explodir_ao_morrer": "cada lacaio que cai explode ({elemento}, {dano} de dano em {raio} m)",
    "poucos_e_fortes": "só {quantidade_pct} dos lacaios permanentes, cada um com +{poder_pct} de vida e dano",
    "almas_por_dano": "a cada {por} de dano dos lacaios, 1 fragmento de alma",
    "raio_salta": "golpes dos lacaios têm {chance_pct} de chance de soltar um raio que salta {saltos} vezes",
    "rastro_venenoso": "os lacaios deixam um rastro que envenena a cada {intervalo} s",
    "guarda_compartilhada": "com um Guardião tumular de pé, você recebe {reducao_pct} menos dano",
    "maldicao_fortalece": "os lacaios causam +{bonus_pct} de dano em amaldiçoados",
    "restos_reerguem": "cada abate tem {chance_pct} de chance de erguer um revenante por {duracao} s",
}


class Contexto:
    def __init__(self) -> None:
        el = ler("elementos")
        self.elementos = {e["id"]: e for e in el["elementos"]}
        self.estados = {e["id"]: e for e in el["estados"]}
        self.reacoes = el["reacoes"]
        armas = ler("armas")
        self.comportamentos = armas["comportamentos"]
        self.armas = armas["armas"]
        self.arma = {a["id"]: a for a in self.armas}
        self.passivas = ler("passivas")["passivas"]
        self.passiva = {p["id"]: p for p in self.passivas}
        self.classes = ler("classes")["classes"]
        self.personagens = ler("personagens")["personagens"]
        rel = ler("reliquias")
        self.reliquias, self.espacos_reliquia = rel["reliquias"], rel["espacos_reliquia"]
        self.equip = ler("equipamentos")
        ini = ler("inimigos")
        self.inimigos = ini["inimigos"]
        self.inimigo = {i["id"]: i for i in self.inimigos}
        self.chefes = ler("chefes")
        self.chefe = {c["id"]: c for c in self.chefes["chefes"]}
        self.biomas = ler("biomas")["biomas"]
        self.dific = ler("dificuldades")
        self.missoes = ler("missoes")["missoes"]
        conq = ler("conquistas")
        self.conquistas, self.recompensa_conquista = conq["conquistas"], conq["recompensa_conquista"]
        self.cosmeticos = ler("cosmeticos")["cosmeticos"]
        builds = ler("builds")
        self.sinergias, self.essencias = builds["sinergias"], builds["essencias"]
        self.essencias_max = 3
        self.invocacoes = ler("invocacoes")

    def elemento(self, eid: str) -> str:
        return self.elementos.get(eid, {}).get("nome", eid or "—")

    def atributo(self, chave: str) -> str:
        if chave.startswith("dano_") and chave[5:] in self.elementos:
            return f"dano de {self.elemento(chave[5:])}"
        return ROTULOS.get(chave, chave)

    def atributos(self, valores: dict) -> str:
        if not valores:
            return "—"
        partes = []
        for chave, valor in valores.items():
            texto = f"+{num(valor)}" if chave in PONTOS else pct(valor)
            if chave in PONTOS and valor < 0:
                texto = num(valor)
            partes.append(f"{texto} de {self.atributo(chave)}")
        return "; ".join(partes)

    def nome_arma(self, aid: str) -> str:
        a = self.arma.get(aid)
        return a["nome"] if a else aid

    def nome_requisito(self, rid: str) -> str:
        if rid in self.passiva:
            return self.passiva[rid]["nome"]
        return {
            "poder_arcano": "Poder arcano",
            "cadencia": "Cadência",
            "nucleo_vital": "Núcleo vital",
            "passos_ligeiros": "Passos ligeiros",
            "projetil_adicional": "Projétil adicional",
            "campo_de_ruptura": "Campo de ruptura",
            "pacto_do_eco": "Pacto do eco",
        }.get(rid, rid)

    def habilidade(self, h: dict) -> str:
        base = h.get("base", {})
        comp = next((x["nome"] for x in self.comportamentos if x["id"] == h.get("comportamento")), h.get("comportamento", "?"))
        partes = [f"**{h.get('nome', '?')}**", f"{comp} de {self.elemento(h.get('elemento', ''))}"]
        valores = ", ".join(f"{ATRIBUTOS_ARMA.get(k, k)} {num(v)}" for k, v in base.items() if v and k != "alvo")
        if valores:
            partes.append(valores)
        estado = h.get("estado_extra", {})
        if estado.get("estado"):
            nome = self.estados.get(estado["estado"], {}).get("nome", estado["estado"])
            partes.append(f"aplica {nome} ({num(estado.get('chance', 1) * 100)}%)")
        return " — ".join(partes) + "."

    def mecanica(self, m: dict) -> str:
        ganhos = "; ".join(f"{FONTES.get(k, k)} +{num(v)}" for k, v in m.get("ganho", {}).items())
        disparo = "na próxima esquiva" if m.get("disparo") == "esquiva" else "sozinha"
        t = f"- Recurso: **{m.get('recurso', '?')}** (máximo {num(m.get('maximo', 0))})\n"
        t += f"- Ganho: {ganhos or '—'}\n"
        t += f"- Cheio, dispara {disparo}; recarga mínima de {num(m.get('recarga', 10))} s entre usos\n"
        t += f"- Habilidade: {self.habilidade(m.get('habilidade', {}))}\n"
        return t

    def efeito(self, ef: dict) -> str:
        tipo = ef.get("tipo", "")
        chance = f"{num(ef.get('chance', 1) * 100)}% de chance" if "chance" in ef else ""
        elem = self.elemento(ef.get("elemento", "")) if ef.get("elemento") else ""
        if tipo == "ao_abater":
            return f"Ao abater: {chance}, explosão de {elem} de {num(ef.get('dano', 0))} em {num(ef.get('raio', 0))} m."
        if tipo == "ao_acertar":
            estado = self.estados.get(ef.get("estado", ""), {}).get("nome", ef.get("estado", ""))
            return f"Ao acertar: {chance} de aplicar {estado}."
        if tipo == "ao_esquivar":
            return f"Ao esquivar: {self.atributos(ef.get('atributos', {})) if ef.get('atributos') else 'efeito'} por {num(ef.get('duracao', 0))} s; escudo +{num(ef.get('escudo', 0))}."
        if tipo == "ao_receber_dano":
            return f"Ao receber dano: {chance}, onda de {elem} de {num(ef.get('dano', 0))} em {num(ef.get('raio', 0))} m."
        if tipo == "vida_baixa":
            return f"Com vida abaixo de {num(ef.get('limite', 0) * 100)}%: {pct(ef.get('dano', 0))} de dano."
        if tipo == "executar":
            return f"Executa inimigos comuns abaixo de {num(ef.get('limite', 0) * 100)}% de vida."
        if tipo == "habilidade":
            h = ef.get("habilidade", {})
            gat = GATILHOS.get(ef.get("gatilho", ""), ef.get("gatilho", ""))
            extra = f" ({chance})" if chance else ""
            if ef.get("recarga"):
                extra += f", no máximo a cada {num(ef['recarga'])} s"
            return f"{gat.capitalize()}{extra}: {self.habilidade(h)}"
        if tipo == "postura":
            modo = "parado" if ef.get("modo") == "parado" else "em movimento"
            return f"Postura {modo}: {self.atributos(ef.get('atributos', {}))}."
        if tipo == "ganho_de_carga":
            fonte = FONTES.get(ef.get("fonte", ""), ef.get("fonte", ""))
            return f"Recurso da classe: +{num(ef.get('valor', 0))} por {fonte}."
        if tipo == "lacaios":
            valores = {}
            for k, v in ef.items():
                if isinstance(v, (int, float)):
                    valores[k] = num(v)
                    valores[k + "_pct"] = f"{num(v * 100)}%"
            valores["elemento"] = elem or "—"
            texto = REGRAS_LACAIOS.get(ef.get("regra", ""), ef.get("regra", "?"))
            for k, v in valores.items():
                texto = texto.replace("{" + k + "}", v)
            return f"Regra dos lacaios: {texto}."
        if tipo == "potencia_estado":
            estado = self.estados.get(ef.get("estado", ""), {}).get("nome", ef.get("estado", ""))
            return f"{estado} {num(ef.get('mult', 1))}× mais forte."
        return json.dumps(ef, ensure_ascii=False)


def cabecalho(
    titulo: str, resumo: str, ordem: int, estado: str = ESTADO_WIKI, versao: str = VERSAO
) -> str:
    return (
        f"---\ntitulo: {titulo}\nresumo: {resumo}\nestado: {estado}\nversao: {versao}\n"
        f"ordem: {ordem}\n---\n{AVISO}\n\n"
    )


NOTA_ESTADO = (
    "Estado **{PUBLICADO}**: está no jogo oficial desde a 0.5-alpha e é coberto por testes "
    "automáticos (`tests/suites/`). Valores de equilíbrio são provisórios.\n\n"
)
NOTA_09 = (
    "Estado **{TESTADO}**: novidade da **0.9-alpha**, implementada e coberta por testes automáticos, "
    "mas **só na prévia** (não publicada). Design `PROPOSTO_NAO_APROVADO`; valores provisórios.\n\n"
)
NOTA_NOVA = (
    "Estado **{PUBLICADO}**: novidade da **0.6-alpha**, publicada no jogo oficial e coberta por testes "
    "automáticos. Valores de equilíbrio são provisórios.\n\n"
)
GATILHOS = {
    "ao_abater": "ao abater",
    "ao_reagir": "ao causar uma reação",
    "ao_esquivar": "ao esquivar",
    "ao_receber_dano": "ao receber dano",
    "habilidade_de_classe": "junto com a habilidade da classe",
}
FONTES = {
    "abate": "abate",
    "reacao": "reação elemental",
    "esquiva": "esquiva",
    "dano_recebido": "dano recebido (por ponto)",
    "acerto": "acerto",
    "movendo": "por segundo andando",
    "parado": "por segundo parado",
    "tempo": "por segundo",
}


def tabela(cab: list[str], linhas: list[list[str]]) -> str:
    out = ["| " + " | ".join(cab) + " |", "|" + "|".join("---" for _ in cab) + "|"]
    for linha in linhas:
        out.append("| " + " | ".join(str(c).replace("|", "\\|") for c in linha) + " |")
    return "\n".join(out) + "\n"


# ------------------------------------------------------------------ páginas


def pagina_classes(c: Contexto) -> dict[str, str]:
    out = {}
    linhas = []
    for k in c.classes:
        des = k["desbloqueio"]
        custo = "livre" if des.get("tipo") == "livre" else f"{des.get('custo', '?')} Ecos"
        linhas.append(
            [
                f"[[personagens/classe-{k['id'].replace('_', '-')}|{k['nome']}]]",
                k["papel"],
                ", ".join(c.elemento(e) for e in k["elementos"]),
                c.nome_arma(k["arma_inicial"]),
                custo,
            ]
        )
    corpo = cabecalho("Classes", "As 12 classes e 36 subclasses jogáveis.", 20)
    corpo += NOTA_ESTADO
    corpo += (
        "A classe é escolhida no menu (**Personagens**). Sem classe, a partida é a original, "
        "com o Raio arcano. Com classe, a partida começa com a arma da classe, a ficha recebe os "
        "atributos e a passiva da classe, e o level-up passa a oferecer as 60 armas e 33 passivas "
        "do arsenal de dados, com mais chance para as afins à classe. No **nível "
        "8** aparece a escolha da subclasse: ela dá uma arma de assinatura (num espaço extra), "
        "atributos e efeitos. A 2ª e a 3ª subclasse pedem maestria 2 e 4 na classe.\n\n"
        "Nenhuma arma ou elemento fica preso à classe: as afinidades só mudam a probabilidade das ofertas.\n\n"
        "**Na 0.6-alpha ({PUBLICADO}):** cada classe ganha um recurso próprio e uma "
        "habilidade que dispara sozinha quando o recurso enche, e cada subclasse ganha uma "
        "especialização que muda essa habilidade. Veja [[personagens/mecanicas-das-classes|Mecânicas "
        "das classes]].\n\n"
    )
    corpo += tabela(["Classe", "Papel", "Elementos", "Arma inicial", "Desbloqueio"], linhas)
    out["personagens/classes.md"] = corpo
    for i, k in enumerate(c.classes):
        des = k["desbloqueio"]
        custo = "livre desde o início" if des.get("tipo") == "livre" else f"{des.get('custo', '?')} Ecos no menu"
        t = cabecalho(f"Classe: {k['nome']}", f"{k['papel']}. {k['estilo']}", 30 + i)
        t += NOTA_ESTADO
        t += f"{k['descricao']}\n\n"
        t += tabela(
            ["Campo", "Valor"],
            [
                ["Papel", k["papel"]],
                ["Estilo", k["estilo"]],
                ["Elementos", ", ".join(c.elemento(e) for e in k["elementos"])],
                ["Atributos", c.atributos(k["atributos"])],
                ["Arma inicial", c.nome_arma(k["arma_inicial"])],
                ["Armas afins", ", ".join(c.nome_arma(a) for a in k["armas_afins"])],
                ["Passiva", f"**{k['passiva']['nome']}**: {k['passiva']['descricao']}"],
                ["Desbloqueio", custo],
            ],
        )
        if k.get("mecanica"):
            t += (
                f"\n## Mecânica da classe: {k['mecanica']['nome']}\n\n"
                "Novidade da 0.6-alpha, publicada no jogo oficial.\n\n"
                f"{k['mecanica'].get('descricao', '')}\n\n" + c.mecanica(k["mecanica"])
            )
            t += (
                "- Posto da habilidade: sobe nos níveis 1, 6, 12, 18 e 24 da partida\n"
                "- Abater um elite enche metade do recurso\n"
            )
            t += pagina_ressonancia(c, k)
        if k.get("efeitos"):
            t += "\n**Efeitos da classe:**\n\n" + "".join(f"- {c.efeito(e)}\n" for e in k["efeitos"])
        if k.get("sinergias"):
            t += "\n**Sinergias:**\n\n" + "".join(f"- {s}\n" for s in k["sinergias"])
        t += "\n## Subclasses\n\n"
        for s in k["subclasses"]:
            m = s.get("desbloqueio", {}).get("maestria", 0)
            t += f"### {s['nome']}\n\n{s['descricao']}\n\n"
            t += f"- Estilo: {s['estilo']}\n"
            t += f"- Elementos: {', '.join(c.elemento(e) for e in s['elementos'])}\n"
            t += f"- Atributos: {c.atributos(s['atributos'])}\n"
            t += f"- Arma de assinatura: {c.nome_arma(s['arma_assinatura'])}\n"
            desbloqueio = "livre" if m == 0 else f"maestria {m} em {k['nome']}"
            t += f"- Desbloqueio: {desbloqueio}\n"
            for e in s.get("efeitos", []):
                t += f"- Efeito: {c.efeito(e)}\n"
            esp = s.get("especializacao")
            if esp:
                t += f"- Especialização ({{PUBLICADO}}, 0.6-alpha): **{esp['nome']}**. {esp['descricao']}\n"
                hab = esp.get("mecanica", {}).get("habilidade")
                if hab:
                    t += f"  - Habilidade: {c.habilidade(hab)}\n"
                ganho = esp.get("mecanica", {}).get("ganho")
                if ganho:
                    t += "  - Ganho do recurso: " + "; ".join(f"{FONTES.get(g, g)} +{num(v)}" for g, v in ganho.items()) + "\n"
            for sin in s.get("sinergias", []):
                t += f"- Sinergia: {sin}\n"
            t += "\n"
        nota = k.get("balanceamento", {}).get("nota")
        if nota:
            t += f"## Nota de equilíbrio\n\n{nota} (vida relativa planejada: {num(k['balanceamento'].get('vida_relativa', 1))}×).\n"
        out[f"personagens/classe-{k['id'].replace('_', '-')}.md"] = t
    linhas = []
    for p in c.personagens:
        linhas.append(
            [
                p["nome"],
                next((k["nome"] for k in c.classes if k["id"] == p.get("classe")), "sem classe"),
                c.atributos(p.get("atributos", {})),
                p["descricao"],
            ]
        )
    t = cabecalho("Personagens da expansão", "Os 13 personagens e a classe natural de cada um.", 25)
    t += NOTA_ESTADO
    t += (
        "Escolher uma classe no menu também escolhe o personagem dela. Os atributos do personagem "
        "somam aos da classe.\n\n"
    )
    t += tabela(["Personagem", "Classe natural", "Atributos", "Descrição"], linhas)
    out["personagens/personagens-da-expansao.md"] = t
    out["personagens/mecanicas-das-classes.md"] = pagina_mecanicas(c)
    return out


def pagina_ressonancia(c: Contexto, k: dict) -> str:
    """Seção da ressonância elemental (0.7-alpha): os ecos que a habilidade solta."""
    res = k["mecanica"].get("ressonancia")
    if not res:
        return ""
    t = (
        f"\n## Ressonância elemental{MARCA_07}\n\n"
        "Cada golpe das armas conta para o elemento da arma. Quando a habilidade dispara, solta também "
        "o **eco** do elemento que mais acertou desde a última vez (a contagem zera). Sem golpes, o eco "
        f"é {c.elemento(res.get('padrao', 'arcano'))}. O rodapé e o painel da build dizem, em texto, qual "
        "é o próximo eco. Testes: `tests/suites/vertical_slice.gd`.\n\n"
    )
    linhas = []
    for el, eco in res.get("ecos", {}).items():
        if eco.get("habilidade"):
            efeito = c.habilidade(eco["habilidade"]).rstrip(".")
        else:
            efeito = f"devolve {num(eco.get('devolve', 0) * 100)}% do recurso"
        if eco.get("repeticoes"):
            efeito += f"; repete {eco['repeticoes']} vezes a cada {num(eco.get('intervalo', 0.6))} s"
        linhas.append([c.elemento(el), eco.get("descricao", ""), efeito])
    t += tabela(["Elemento", "Eco", "Efeito"], linhas)
    return t


def pagina_mecanicas(c: Contexto) -> str:
    t = cabecalho(
        "Mecânicas das classes",
        "Recurso, habilidade e especializações das 12 classes (0.6-alpha).",
        22,
        "TESTADO",
        VERSAO_NOVA,
    )
    t += NOTA_NOVA
    t += (
        "Com classe, a partida ganha um **recurso** próprio (o medidor ao lado da esquiva). Ele enche "
        "com o que a classe faz de melhor: abates, reações elementais, esquivas, dano recebido, acertos, "
        "andar ou ficar parado. Cheio, a **habilidade da classe** dispara sozinha, sem botão (o Cavaleiro "
        "e outras classes de investida guardam a carga para a próxima esquiva). Entre dois usos há uma "
        "recarga mínima de 10 s. A habilidade fica mais forte nos níveis 1, 6, 12, 18 e 24 (posto 1 a 5), "
        "e abater um elite enche metade do recurso.\n\n"
        "A **subclasse** escolhida no nível 8 traz uma **especialização**: troca a habilidade, muda o "
        "ganho do recurso ou acrescenta efeitos com gatilho (ao abater, ao reagir, ao esquivar, ao "
        "receber dano) e posturas (bônus parado ou em movimento). As habilidades usam os mesmos "
        "comportamentos das armas: nova, zona, cadeia, barreira, invocação temporária, transformação "
        "e outros. Sem classe, nada disso existe: a partida é a original.\n\n"
        "Testes: `tests/suites/identidade_das_classes.gd`.\n\n"
    )
    linhas = []
    for k in c.classes:
        m = k.get("mecanica", {})
        linhas.append(
            [
                f"[[personagens/classe-{k['id'].replace('_', '-')}|{k['nome']}]]",
                m.get("recurso", "—"),
                ", ".join(FONTES.get(g, g) for g in m.get("ganho", {})),
                m.get("habilidade", {}).get("nome", "—"),
                "esquiva" if m.get("disparo") == "esquiva" else "automático",
                "; ".join(s.get("especializacao", {}).get("nome", "—") for s in k["subclasses"]),
            ]
        )
    t += tabela(["Classe", "Recurso", "Enche com", "Habilidade", "Disparo", "Especializações"], linhas)
    return t


def atributos_arma(c: Contexto, arma: dict) -> str:
    base = next(b["base"] for b in c.comportamentos if b["id"] == arma["comportamento"])
    valores = dict(base)
    valores.update(arma["base"])
    return ", ".join(f"{ATRIBUTOS_ARMA.get(k, k)} {num(v)}" for k, v in valores.items() if v)


def paginas_armas(c: Contexto) -> dict[str, str]:
    out = {}
    t = cabecalho(
        "Arsenal da expansão",
        f"{len(c.armas)} armas orientadas a dados, em {len(c.comportamentos)} comportamentos.",
        50,
    )
    t += NOTA_ESTADO
    t += (
        "Cada arma usa um **comportamento** reutilizável (o código) e uma linha de dados "
        "(`data/armas.json`). No nível N, cada atributo vale `base × (1 + crescimento × (N − 1))`, "
        "mais os **marcos** (somas) dos níveis 3 e 5. Nível máximo: 5. Com o nível 5 e a passiva "
        "pedida, a arma pode **evoluir**. As armas só aparecem em partidas com classe.\n\n"
        "Todas as armas de ataque causam dano numa partida real (teste "
        "`test_todas_as_armas_causam_dano`); as de suporte (Estandarte dos mortos e Lanterna de "
        "almas) não atacam e são conferidas na suíte `lacaios`.\n\n"
    )
    linhas = []
    for b in c.comportamentos:
        armas = [a for a in c.armas if a["comportamento"] == b["id"]]
        linhas.append(
            [
                f"[[armas/comportamento-{b['id']}|{b['nome']}]]{marca(b['id'])}",
                str(len(armas)),
                ", ".join(nm(a) for a in armas),
            ]
        )
    t += tabela(["Comportamento", "Armas", "Lista"], linhas)
    out["armas/arsenal-da-expansao.md"] = t
    for i, b in enumerate(c.comportamentos):
        armas = [a for a in c.armas if a["comportamento"] == b["id"]]
        novo = b["id"] in NOVOS_09
        t = cabecalho(
            f"Comportamento: {b['nome']}",
            f"{len(armas)} armas que usam o comportamento {b['nome']}.",
            60 + i,
            "TESTADO" if novo else ESTADO_WIKI,
            VERSAO_09 if novo else VERSAO,
        )
        t += NOTA_09 if novo else NOTA_ESTADO
        t += "Valores base do comportamento: " + ", ".join(
            f"{ATRIBUTOS_ARMA.get(k, k)} {num(v)}" for k, v in b["base"].items()
        ) + ".\n\n"
        for a in armas:
            evo = a["evolucao"]
            req = ", ".join(f"{c.nome_requisito(k)} nível {v}" for k, v in evo["requer"].items())
            t += f"## {nm(a)}\n\n{a['descricao']}\n\n"
            if a.get("lacaio"):
                arq = next((x for x in c.invocacoes["arquetipos"] if x["id"] == a["lacaio"]), {})
                t += f"- Lacaio: **{arq.get('nome', a['lacaio'])}** ({arq.get('papel', '')}); ver [[combate/lacaios|Lacaios]]\n"
            t += f"- Elemento: {c.elemento(a['elemento'])}"
            if a.get("estado_extra"):
                extra = a["estado_extra"]
                nome = c.estados.get(extra["estado"], {}).get("nome", extra["estado"])
                t += f" · {num(extra.get('chance', 1) * 100)}% de chance de aplicar {nome}"
            t += "\n"
            t += f"- Nível 1: {atributos_arma(c, a)}\n"
            t += "- Crescimento por nível: " + ", ".join(
                f"{ATRIBUTOS_ARMA.get(k, k)} {pct(v)}" for k, v in a["crescimento"].items()
            ) + "\n"
            for nivel, soma in sorted(a["marcos"].items()):
                t += f"- Marco do nível {nivel}: " + ", ".join(
                    f"{ATRIBUTOS_ARMA.get(k, k)} +{num(v)}" for k, v in soma.items()
                ) + "\n"
            mult = ", ".join(f"{ATRIBUTOS_ARMA.get(k, k)} ×{num(v)}" for k, v in evo.get("mult", {}).items())
            soma = ", ".join(f"{ATRIBUTOS_ARMA.get(k, k)} +{num(v)}" for k, v in evo.get("soma", {}).items())
            t += f"- **Evolução: {evo['nome']}** (nível 5 + {req}): {evo['descricao']}"
            extras = "; ".join(x for x in (mult, soma) if x)
            t += f" ({extras})\n\n" if extras else "\n\n"
            t += f"Etiquetas: {', '.join(a.get('etiquetas', []))}.\n\n"
        out[f"armas/comportamento-{b['id']}.md"] = t
    return out


def paginas_combate(c: Contexto) -> dict[str, str]:
    out = {}
    t = cabecalho("Elementos", "Os 11 elementos e o Físico, com o estado que cada um aplica.", 40)
    t += NOTA_ESTADO
    t += (
        "Todo golpe tem um elemento. O dano passa pela **resistência** ou **vulnerabilidade** do "
        "inimigo àquele elemento, depois pelo estado e pelas [[combate/reacoes|reações]]. "
        "O Físico é reduzido pela armadura do inimigo. Testes: `tests/suites/elementos.gd` "
        "(cada elemento aplica o seu estado; cada reação dispara).\n\n"
    )
    t += tabela(
        ["Elemento", "Estado aplicado", "Descrição"],
        [
            [e["nome"], c.estados.get(e["estado"], {}).get("nome", "—"), e["descricao"]]
            for e in c.elementos.values()
        ],
    )
    t += "\n## Estados\n\n"
    linhas = []
    for s in c.estados.values():
        linhas.append(
            [
                s["nome"],
                c.elemento(s["elemento"]) if s["elemento"] else "reações e efeitos",
                f"{num(s['duracao'])} s",
                str(s["max_acumulos"]),
                s["descricao"],
            ]
        )
    t += tabela(["Estado", "Origem", "Duração", "Acúmulos", "Efeito"], linhas)
    t += (
        "\nOs chefes não congelam (o terceiro acúmulo de Resfriado só desacelera). "
        "A potência dos estados cresce com o atributo *potência dos estados*.\n"
    )
    out["combate/elementos.md"] = t
    t = cabecalho("Reações elementais", "As 12 combinações de estado e elemento.", 41)
    t += NOTA_ESTADO
    t += (
        "Uma reação acontece quando um golpe de um elemento atinge um inimigo que já tem certo "
        "estado. O estado é consumido. O dano das reações cresce com o atributo *dano das "
        "reações*. O resultado aparece na tela de resultados (\"Reações elementais\").\n\n"
    )
    t += tabela(
        ["Reação", "Estado no alvo", "Elemento do golpe", "Efeito"],
        [
            [r["nome"], c.estados[r["estado"]]["nome"], c.elemento(r["elemento"]), r["descricao"]]
            for r in c.reacoes
        ],
    )
    out["combate/reacoes.md"] = t
    t = cabecalho("Defesa do jogador", "Armadura, escudo, esquiva, regeneração, roubo de vida e resistências.", 42)
    t += NOTA_ESTADO
    t += (
        "Antes de tirar vida, o dano passa por esta ordem (`Player._mitigate`):\n\n"
        "1. **Chance de esquiva**: evita o golpe inteiro (limite de 60%).\n"
        "2. **Redução de dano**: porcentagem (limite de 75%).\n"
        "3. **Armadura**: o dano é multiplicado por `30 / (30 + armadura)`; 30 de armadura = metade.\n"
        "4. **Resistência elemental**: vale para tudo que não é contato (limite de 60%).\n"
        "5. **Escudo**: absorve o que sobrou; recarrega depois de alguns segundos sem levar golpe.\n\n"
        "Também existem **regeneração** (vida por segundo), **roubo de vida** (fração do dano causado "
        "que volta como vida), **espinhos** (dano em quem encosta) e **barreiras** (armas do "
        "comportamento Barreira, que dão escudo e redução de dano). Testes: "
        "`test_defesa_armadura_reducao_e_esquiva`, `test_espinhos_ferem_quem_encosta`, "
        "`test_barreira_da_escudo_ao_jogador`, `test_critico_e_roubo_de_vida`.\n"
    )
    out["combate/defesa.md"] = t
    return out


def paginas_progressao(c: Contexto) -> dict[str, str]:
    out = {}
    t = cabecalho("Passivas da expansão", "33 passivas de partida, incluindo uma afinidade por elemento.", 40)
    t += NOTA_ESTADO
    t += (
        "Aparecem no level-up das partidas com classe, junto das 7 melhorias originais. As afinidades "
        "elementais têm mais chance quando o elemento é da classe ou da subclasse.\n\n"
    )
    t += tabela(
        ["Passiva", "Por nível", "Máximo", "Descrição"],
        [[nm(p), c.atributos(p["por_nivel"]), str(p["max"]), p["descricao"]] for p in c.passivas],
    )
    out["progressao/passivas-da-expansao.md"] = t
    t = cabecalho("Maestria", "Nível por classe que libera subclasses.", 41)
    t += NOTA_ESTADO
    t += (
        "Cada partida com classe dá pontos de maestria àquela classe: 1 a cada 10 s de partida, "
        "1 a cada 50 abates e 30 pela vitória. Cada 100 pontos sobem um nível, até o 10. "
        "Maestria 2 libera a 2ª subclasse e maestria 4, a 3ª. A tela **Coleção** mostra a maestria "
        "de cada classe. Teste: `test_subclasse_bloqueada_pela_maestria`, `test_fim_de_partida_atualiza_perfil`.\n"
    )
    out["progressao/maestria.md"] = t
    t = cabecalho("Conquistas", f"{len(c.conquistas)} conquistas permanentes.", 42)
    t += NOTA_ESTADO
    t += f"Cada conquista dá **{c.recompensa_conquista} Ecos**, uma única vez. Teste: `test_conquistas_dao_ecos_uma_vez`.\n\n"
    t += tabela(
        ["Conquista", "Objetivo", "Tipo", "Meta"],
        [[nm(a), a["descricao"], a["tipo"], num(a["meta"])] for a in c.conquistas],
    )
    out["progressao/conquistas.md"] = t
    t = cabecalho("Missões", f"{len(c.missoes)} objetivos de partida.", 43)
    t += NOTA_ESTADO
    t += (
        "A missão é escolhida no menu (**Missões**). Concluí-la dá Ecos extras ao fim da partida. "
        "Teste: `test_missoes_concluem`.\n\n"
    )
    t += tabela(
        ["Missão", "Objetivo", "Recompensa"],
        [[nm(m), m["descricao"], f"{m['recompensa']} Ecos"] for m in c.missoes],
    )
    out["progressao/missoes.md"] = t
    d = c.dific
    t = cabecalho("Dificuldades e maldições", "3 dificuldades e 8 maldições que mudam a partida.", 44)
    t += NOTA_ESTADO
    t += (
        "Escolhidas no menu (**Missões**). A dificuldade Lenda pede uma vitória. Maldições somam "
        "riscos e aumentam a recompensa em Ecos. Teste: `test_dificuldade_e_maldicoes`.\n\n"
    )
    t += tabela(
        ["Dificuldade", "Vida dos inimigos", "Dano dos inimigos", "Quantidade", "Recompensa", "Descrição"],
        [
            [x["nome"], f"{num(x['vida_inimigos'])}×", f"{num(x['dano_inimigos'])}×", f"{num(x['quantidade'])}×", f"{num(x['recompensa'])}×", x["descricao"]]
            for x in d["dificuldades"]
        ],
    )
    t += "\n" + tabela(
        ["Maldição", "Efeito", "Recompensa extra"],
        [[m["nome"], m["descricao"], pct(m.get("recompensa", 0))] for m in d["maldicoes"]],
    )
    out["progressao/dificuldades-e-maldicoes.md"] = t
    t = cabecalho("Cosméticos", f"{len(c.cosmeticos)} cores de personagem compradas com Ecos.", 45)
    t += NOTA_ESTADO
    t += "Só visuais. Comprados e vestidos na tela **Equipamento**. Teste: `test_cosmetico_compra_e_veste`.\n\n"
    t += tabela(["Cosmético", "Cor", "Custo"], [[x["nome"], f"`{x.get('cor', '')}`", f"{x['custo']} Ecos"] for x in c.cosmeticos])
    out["progressao/cosmeticos.md"] = t
    t = cabecalho("Bestiário e coleção", "Registro permanente de abates, relíquias e armas vistas.", 46)
    t += NOTA_ESTADO
    t += (
        "A tela **Coleção** do menu mostra conquistas, maestria por classe, o bestiário (abates por "
        "tipo de inimigo, somados entre partidas), as relíquias já encontradas e o arsenal. "
        "Tudo fica no perfil do save (versão 2). Teste: `test_colecao_mostra_conquistas_e_bestiario`.\n"
    )
    out["progressao/bestiario-e-colecao.md"] = t
    out["progressao/sinergias.md"] = pagina_sinergias(c)
    return out


def requisitos_sinergia(c: Contexto, r: dict) -> str:
    partes = []
    nomes = {k["id"]: k["nome"] for k in c.classes}
    subs = {s["id"]: s["nome"] for k in c.classes for s in k["subclasses"]}
    comps = {x["id"]: x["nome"] for x in c.comportamentos}
    if r.get("classe"):
        partes.append("classe " + " ou ".join(nomes.get(x, x) for x in r["classe"]))
    if r.get("subclasse"):
        partes.append("subclasse " + " ou ".join(subs.get(x, x) for x in r["subclasse"]))
    for e, n in r.get("elementos", {}).items():
        partes.append(f"{n} arma{'s' if n > 1 else ''} de {c.elemento(e)}")
    for b, n in r.get("comportamentos", {}).items():
        partes.append(f"{n}× {comps.get(b, b)}")
    rotulos = {
        "elementos_distintos": "elementos diferentes nas armas",
        "evolucoes": "arma(s) evoluída(s)",
        "reliquias": "relíquias",
        "essencias": "essências de elite",
    }
    for chave, rot in rotulos.items():
        if r.get(chave):
            partes.append(f"{r[chave]} {rot}")
    return "; ".join(partes)


def pagina_sinergias(c: Contexto) -> str:
    t = cabecalho(
        "Sinergias de build",
        f"As {len(c.sinergias)} sinergias entre classe, subclasse, armas, elementos e itens (0.6-alpha).",
        45,
        "TESTADO",
        VERSAO_NOVA,
    )
    t += NOTA_NOVA
    t += (
        "Nas partidas **com classe**, a composição da build ativa **sinergias**: bônus que aparecem "
        "sozinhos quando os requisitos são cumpridos e somem se deixarem de ser (por exemplo, ao trocar "
        "uma arma). Os requisitos combinam classe, subclasse, elementos e comportamentos das armas, "
        "evoluções, relíquias e [[itens/essencias-de-elite|essências de elite]]. Ao ativar, a tela mostra "
        "um aviso; o cartão de uma arma no level-up diz qual sinergia ela ativaria (\"ativa: Inferno\"); "
        "a pausa lista as sinergias ativas. Sem classe, não há sinergias. Testes: "
        "`tests/suites/builds_e_recompensas.gd`.\n\n"
    )
    t += tabela(
        ["Sinergia", "Requisitos", "Bônus", "Descrição"],
        [
            [
                x["nome"] + marca(x["id"]),
                requisitos_sinergia(c, x["requisitos"]),
                " ".join(
                    [c.atributos(x.get("atributos", {}))] + [c.efeito(e) for e in x.get("efeitos", [])]
                ),
                x["descricao"],
            ]
            for x in c.sinergias
        ],
    )
    return t


def pagina_essencias(c: Contexto) -> str:
    t = cabecalho(
        "Baú de elite e essências",
        "A recompensa dos elites nas partidas com classe (0.6-alpha).",
        15,
        "TESTADO",
        VERSAO_NOVA,
    )
    t += NOTA_NOVA
    t += (
        "Nas partidas **com classe**, todo elite abatido deixa um **baú de elite** no lugar onde morreu "
        "(sem classe, o elite dá só a recompensa original: orbes e cura). O baú abre ao encostar e oferece "
        "**três escolhas de natureza diferente**, para a decisão ter peso:\n\n"
        "1. uma **essência** do tipo do elite (ou, se as essências desse tipo já foram pegas ou os "
        f"{c.essencias_max} espaços estão cheios, o **Eco da elite**: dispara na hora a habilidade da classe);\n"
        "2. **+1 nível** numa arma que o jogador já tem;\n"
        "3. um **equipamento persistente**.\n\n"
        "A raridade do baú segue o risco: **raro** nas dificuldades comuns e **épico** quando o "
        "multiplicador de recompensa da dificuldade é 1,3 ou mais. Abater o elite também enche metade do "
        "recurso da classe.\n\n"
        f"Cabem **{c.essencias_max} essências** por partida, cada uma só uma vez. Três essências ativam a "
        "sinergia **Caçador de elites** ([[progressao/sinergias|sinergias]]). Testes: "
        "`tests/suites/builds_e_recompensas.gd`.\n\n"
    )
    t += tabela(
        ["Essência", "Elite", "Atributos", "Efeitos", "Descrição"],
        [
            [
                e["nome"],
                e["elite"],
                c.atributos(e.get("atributos", {})),
                " ".join(c.efeito(x) for x in e.get("efeitos", [])) or "—",
                e["descricao"],
            ]
            for e in c.essencias
        ],
    )
    return t


def paginas_itens(c: Contexto) -> dict[str, str]:
    out = {}
    eq = c.equip
    t = cabecalho("Baús", "Baús de quatro raridades que oferecem relíquias, armas, equipamentos e mais.", 10)
    t += NOTA_ESTADO
    t += (
        "Baús só existem nas **partidas com classe** (sem classe, a partida é a original). Um baú "
        "aparece no chão a cada 75 s, o primeiro aos 40 s (maldição Escassez aumenta o "
        "intervalo); 12% deles são **secretos** (longe e lendários). Completar uma Fenda do Eco deixa "
        "um baú raro ou melhor; o chefe deixa um baú **lendário** e um equipamento. O baú abre ao encostar "
        "e pausa a partida com até 3 opções: relíquia, arma, equipamento persistente, passiva, cura ou Ecos.\n\n"
        "Raridade sorteada com pesos 62 / 26 / 9,5 / 2,5 (comum, raro, épico, lendário); a **sorte** "
        "multiplica o peso de cada raridade acima da comum por (1 + sorte)^posição. Testes: "
        "`tests/suites/saque_e_equipamento.gd`.\n\n"
        "## Mudanças da 0.6-alpha ({PUBLICADO})\n\n"
        "- Os baús do tempo ficam mais espaçados: **a cada 120 s** (eram 75 s), para conter a inflação "
        "de poder agora que as classes têm habilidade própria.\n"
        "- Cada **elite** abatido deixa um [[itens/essencias-de-elite|baú de elite]], com escolhas "
        "ligadas ao tipo do elite e raridade pelo risco da dificuldade.\n"
    )
    out["itens/baus.md"] = t
    out["itens/essencias-de-elite.md"] = pagina_essencias(c)
    t = cabecalho("Relíquias", f"{len(c.reliquias)} relíquias de partida.", 20)
    t += NOTA_ESTADO
    t += f"Encontradas em baús. Cabem **{c.espacos_reliquia}** por partida. Teste: `test_reliquia_soma_atributos_e_tem_limite`.\n\n"
    t += tabela(
        ["Relíquia", "Raridade", "Atributos", "Efeitos", "Descrição"],
        [
            [r["nome"] + marca(r["id"]), r["raridade"], c.atributos(r.get("atributos", {})), " ".join(c.efeito(e) for e in r.get("efeitos", [])) or "—", r["descricao"]]
            for r in c.reliquias
        ],
    )
    out["itens/reliquias.md"] = t
    t = cabecalho("Equipamento persistente", "Itens que ficam no perfil: raridades, afixos, conjuntos e únicos.", 30)
    t += NOTA_ESTADO
    t += (
        "O equipamento fica no **perfil**, separado do inventário da partida. Itens achados em baús "
        "e no chefe entram no inventário ao fim da partida (até "
        f"{eq['inventario_max']} itens). Na tela **Equipamento** do menu, toque para equipar; itens "
        "não equipados podem ser **reciclados** em Ecos. O que está equipado soma na ficha da próxima "
        "partida com classe. Testes: `test_equipamento_gerado_tem_afixos`, `test_conjunto_da_bonus_por_pecas`, "
        "`test_inventario_equipar_e_reciclar`, `test_equipamento_entra_na_ficha_da_partida`.\n\n"
        "## Raridades\n\n"
    )
    t += tabela(
        ["Raridade", "Afixos", "Peso", "Poder"],
        [[r["nome"], str(r["afixos"]), num(r["peso"]), f"{num(r['poder'])}×"] for r in eq["raridades"]],
    )
    t += "\n## Espaços\n\n" + tabela(
        ["Espaço", "Atributo base"], [[s["nome"], c.atributos(s["base"])] for s in eq["espacos"]]
    )
    t += "\n## Afixos\n\n" + tabela(
        ["Afixo", "Atributo", "Valor por item comum"],
        [[a["id"], c.atributo(a["atributo"]), num(a["valor"])] for a in eq["afixos"]],
    )
    t += "\n## Conjuntos\n\n" + tabela(
        ["Conjunto", "Bônus"],
        [[nm(s), "; ".join(f"{n} peças: {c.atributos(b)}" for n, b in s["bonus"].items())] for s in eq["conjuntos"]],
    )
    t += "\n## Únicos\n\n" + tabela(
        ["Item", "Espaço", "Atributos", "Conjunto", "Descrição"],
        [[nm(u), u["espaco"], c.atributos(u["atributos"]), u.get("conjunto") or "—", u["descricao"]] for u in eq["unicos"]],
    )
    out["itens/equipamento-persistente.md"] = t
    return out


def paginas_mundo(c: Contexto) -> dict[str, str]:
    out = {}
    t = cabecalho("Inimigos da expansão", f"{len(c.inimigos)} inimigos novos com resistências e vulnerabilidades.", 50)
    t += NOTA_ESTADO
    t += (
        "Aparecem nos biomas da expansão, somados aos 8 tipos originais. Vida e velocidade são "
        "multiplicadores sobre a base. Resistências reduzem e vulnerabilidades aumentam o dano daquele "
        "elemento; imunidades impedem estados. Testes: `test_inimigos_de_dados_no_enemy_types`, "
        "`test_inimigos_tem_resistencia_e_vulnerabilidade`, `test_investida_e_invocador`.\n\n"
    )

    def mapa(d: dict) -> str:
        return ", ".join(f"{c.elemento(k)} {pct(v)}" for k, v in d.items()) or "—"

    t += tabela(
        ["Inimigo", "Comportamento", "Papel", "Vida", "Veloc.", "Contato", "Resistências", "Vulnerabilidades", "Biomas"],
        [
            [nm(i), i["comportamento"], i["papel"], f"{num(i['vida'])}×", num(i["velocidade"]), num(i["contato"]), mapa(i["resistencias"]), mapa(i["vulnerabilidades"]), ", ".join(i["biomas"])]
            for i in c.inimigos
        ],
    )
    out["inimigos/inimigos-da-expansao.md"] = t
    t = cabecalho("Chefes por bioma", f"As {len(c.chefes['chefes'])} variantes do chefe, uma por bioma.", 20)
    t += NOTA_ESTADO
    nomes = {"investida": "Investida", "erupcao": "Erupção", "rajada": "Rajada", "prisao": "Prisão", "onda": "Onda de choque", "ritual": "Ritual"}
    t += (
        "Cada bioma troca o chefe do fim da partida por uma variante: o mesmo controlador modular "
        "(`BossController`), com outro nome, cor, vida, ordem de ataques, resistências e "
        "vulnerabilidades. Abaixo de 50% de vida, todos entram na fase 2 (mais rápidos). "
        "Teste: `test_todos_os_biomas_montam_a_partida`.\n\n"
        f"**3ª fase{MARCA_08}:** os chefes regionais (todos menos a Sentinela do Eco) entram numa "
        "3ª fase com 25% de vida: avisos ainda mais curtos, reforços e a **Onda de choque** no "
        "rodízio (o chefe brilha e um anel se espalha pelo chão; quem está na borda quando ela passa "
        "leva dano, e a esquiva atravessa a onda). Teste: `tests/suites/regioes_e_desafios.gd`.\n\n"
        f"**Ritual{MARCA_09}:** o Rei sem túmulo (Necrópole) para e canaliza por 3,5 s, vulnerável "
        "(+50% de dano), chamando 3 servos e drenando os lacaios do jogador a até 7 m. Se levar 8% "
        "da vida máxima de dano durante o canal, o ritual **quebra** e ele fica atordoado (ainda "
        "vulnerável). Se terminar, cura 5% da vida e solta uma explosão avisada de 4,5 m. Pune "
        "exército parado e recompensa dano concentrado na hora certa. Teste: "
        "`tests/suites/necropole.gd`.\n\n"
    )

    def fases(x: dict) -> str:
        partes = []
        for i, f in enumerate(x.get("fases", []), start=1):
            texto = f"{i}: {pct(f.get('limite', 1))} da vida, tempo ×{num(f.get('tempo', 1))}"
            if f.get("ataque"):
                texto += f", + {nomes.get(f['ataque'], f['ataque'])}"
            if f.get("reforcos"):
                texto += f", {f['reforcos']} reforços"
            partes.append(texto)
        return "; ".join(partes) or "—"

    t += tabela(
        ["Chefe", "Bioma", "Vida", "Ataques (ordem)", "Fases", "Resistências", "Vulnerabilidades"],
        [
            [nm(x), x["bioma"], f"{num(x['vida'])}×", " → ".join(nomes.get(a, a) for a in x["ataques"]), fases(x), mapa(x["resistencias"]), mapa(x["vulnerabilidades"])]
            for x in c.chefes["chefes"]
        ],
    )
    out["chefes/chefes-por-bioma.md"] = t
    t = cabecalho("Biomas", f"Os {len(c.biomas)} biomas: chão, inimigos, perigos, obstáculos e chefe.", 10)
    t += NOTA_ESTADO
    t += (
        "Escolhidos no menu (**Missões**). Cada bioma muda a cor do chão, soma inimigos próprios ao "
        "sorteio, espalha obstáculos, perigos e altares, e troca o chefe. Os biomas são liberados "
        "por vitórias. Testes: `test_todos_os_biomas_montam_a_partida`, `test_obstaculos_empurram_e_altar_cura`.\n\n"
    )
    linhas = []
    for b in c.biomas:
        des = b["desbloqueio"]
        if des.get("tipo") == "livre":
            desb = "livre"
        else:
            onde = next((x["nome"] for x in c.biomas if x["id"] == des.get("bioma")), des.get("bioma", ""))
            desb = f"{des.get('vitorias', 1)} vitória(s)" + (f" em {onde}" if onde else "")
        linhas.append(
            [nm(b), ", ".join(c.inimigo[i]["nome"] for i in b["inimigos"]) or "só os originais", b.get("perigo") or "—", b.get("obstaculo", "—"), c.chefe[b["chefe"]]["nome"], desb]
        )
    t += tabela(["Bioma", "Inimigos próprios", "Perigo", "Obstáculo", "Chefe", "Desbloqueio"], linhas)
    t += (
        "\n## Obstáculos, perigos e altares\n\n"
        "Na **Planície sem classe**, a arena é a original: sem obstáculos, perigos nem altares, e com o "
        "chão de sempre. Nos outros casos, o mundo é dividido em blocos de 16 m gerados com semente "
        "ao redor do jogador. Nada nasce a "
        "menos de 4 m do ponto de partida.\n\n"
        "- **Obstáculo**: bloqueia e empurra o jogador.\n"
        "- **Perigo**: lama, gelo e covas abertas (Necrópole) deixam o jogador 30% mais lento; fogo e "
        "sombra causam 5 de dano por segundo.\n"
        "- **Lápides** (Necrópole): obstáculos em laje, altos e finos.\n"
        "- **Altar**: ao encostar, cura 30% da vida (uma vez).\n"
    )
    for b in c.biomas:
        ev = b.get("evento_regional")
        if not ev:
            continue
        bolhas = ev.get("bolhas", {})
        coleta = ev.get("coleta", {})
        item = coleta.get("plural", coleta.get("nome", "Lírio").lower() + "s")
        perigo = bolhas.get("nome", "Bolha de lodo")
        marca_ev = marca(ev["id"]) or MARCA_07
        efeito = ""
        if bolhas.get("lento"):
            lento = bolhas["lento"]
            efeito = (
                f" e deixa {pct(1 - float(lento.get('fator', 0.6))).lstrip('+')} mais lento por "
                f"{num(lento.get('duracao', 1.5))} s"
            )
        if bolhas.get("queimadura"):
            q = bolhas["queimadura"]
            efeito = f" e queima ({num(q.get('dps', 4))} de dano/s por {num(q.get('duracao', 3))} s)"
        rel = next((r["nome"] for r in c.reliquias if r["id"] == b.get("reliquia_regional")), "—")
        teste = "`tests/suites/vertical_slice.gd`"
        if ev["id"] in NOVOS_08:
            teste = "`tests/suites/regioes_e_desafios.gd`"
        elif ev["id"] in NOVOS_09:
            teste = "`tests/suites/necropole.gd`"
        t += (
            f"\n## Evento regional: {ev['nome']} ({b['nome']}){marca_ev}\n\n"
            f"Só nas partidas com classe no bioma {b['nome']}. Aos {num(ev.get('inicio', 75))} s e depois a cada "
            f"{num(ev.get('intervalo', 150))} s, aparecem {ev.get('quantidade', 4)} {item} a "
            f"{num(ev['distancia'][0])}–{num(ev['distancia'][1])} m do jogador. Coletar todos em "
            f"{num(ev.get('duracao', 25))} s deixa um **baú regional**, que traz a relíquia **{rel}**. "
            f"Enquanto o evento dura, o perigo **{perigo}** (raio {num(bolhas.get('raio', 2))} m, "
            f"{num(bolhas.get('dano', 10))} de dano{efeito}) é avisado no chão {num(bolhas.get('atraso', 1.1))} s "
            "antes. A primeira vez que o evento é completado dá "
            f"{ev.get('recompensa', {}).get('ecos_primeira_vez', 0)} Ecos; vencer o chefe do bioma libera "
            "a relíquia da região para os baús comuns. O bioma também tem neblina, luz e som ambiente "
            f"próprios. Testes: {teste}.\n"
        )
    out["mapas/biomas.md"] = t
    return out


def catalogo_tecnico(c: Contexto) -> str:
    t = "# Catálogo 40 — Conteúdo da expansão (dados)\n\n" + AVISO + "\n\n"
    t += (
        "Fonte: `data/*.json`, lidos por `ContentDB` e validados por `ContentValidator` "
        "(teste `test_catalogos_carregam_sem_problemas`). Estado: `IMPLEMENTADO` e `TESTADO` "
        "(testes automáticos); `PROPOSTO_NAO_APROVADO` no eixo de design até o proprietário aprovar. "
        "Páginas detalhadas na Wiki (categorias Personagens, Armas, Combate, Itens, Inimigos, Chefes, "
        "Mapas e Progressão).\n\n## Quantidades\n\n"
    )
    t += tabela(
        ["Tabela", "Quantidade"],
        [
            ["Elementos (com o Físico)", str(len(c.elementos))],
            ["Estados", str(len(c.estados))],
            ["Reações", str(len(c.reacoes))],
            ["Classes", str(len(c.classes))],
            ["Subclasses", str(sum(len(k["subclasses"]) for k in c.classes))],
            ["Personagens", str(len(c.personagens))],
            ["Comportamentos de arma", str(len(c.comportamentos))],
            ["Armas de dados (cada uma com evolução)", str(len(c.armas))],
            ["Passivas de dados", str(len(c.passivas))],
            ["Relíquias", str(len(c.reliquias))],
            ["Raridades de equipamento", str(len(c.equip["raridades"]))],
            ["Espaços de equipamento", str(len(c.equip["espacos"]))],
            ["Afixos", str(len(c.equip["afixos"]))],
            ["Conjuntos", str(len(c.equip["conjuntos"]))],
            ["Únicos", str(len(c.equip["unicos"]))],
            ["Inimigos de dados", str(len(c.inimigos))],
            ["Chefes (variantes)", str(len(c.chefes["chefes"]))],
            ["Biomas", str(len(c.biomas))],
            ["Dificuldades", str(len(c.dific["dificuldades"]))],
            ["Maldições", str(len(c.dific["maldicoes"]))],
            ["Missões", str(len(c.missoes))],
            ["Conquistas", str(len(c.conquistas))],
            ["Cosméticos", str(len(c.cosmeticos))],
            ["Mecânicas de classe (0.6-alpha)", str(sum(1 for k in c.classes if k.get("mecanica")))],
            ["Especializações de subclasse (0.6-alpha)", str(sum(1 for k in c.classes for s in k["subclasses"] if s.get("especializacao")))],
            ["Sinergias de build (0.6-alpha)", str(len(c.sinergias))],
            ["Essências de elite (0.6-alpha)", str(len(c.essencias))],
        ],
    )
    t += "\n## Mecânicas das classes (0.6-alpha)\n\n"
    t += tabela(
        ["Classe", "Recurso", "Máximo", "Ganho", "Habilidade", "Disparo"],
        [
            [
                f"`{k['id']}`",
                k["mecanica"]["recurso"],
                num(k["mecanica"]["maximo"]),
                ", ".join(f"{g} {num(v)}" for g, v in k["mecanica"]["ganho"].items()),
                f"{k['mecanica']['habilidade']['nome']} (`{k['mecanica']['habilidade']['comportamento']}`)",
                k["mecanica"].get("disparo", "auto"),
            ]
            for k in c.classes
            if k.get("mecanica")
        ],
    )
    t += "\n## Armas (id → comportamento, elemento, evolução)\n\n"
    t += tabela(
        ["id", "Nome", "Comportamento", "Elemento", "Evolução", "Requisito"],
        [
            [f"`{a['id']}`", a["nome"], a["comportamento"], a["elemento"], a["evolucao"]["nome"], ", ".join(f"{k} {v}" for k, v in a["evolucao"]["requer"].items())]
            for a in c.armas
        ],
    )
    t += "\n## Classes e subclasses (id)\n\n"
    t += tabela(
        ["Classe", "Arma inicial", "Subclasses (arma de assinatura, maestria)"],
        [
            [f"`{k['id']}`", f"`{k['arma_inicial']}`", "; ".join(f"`{s['id']}` (`{s['arma_assinatura']}`, {s['desbloqueio'].get('maestria', 0)})" for s in k["subclasses"])]
            for k in c.classes
        ],
    )
    t += "\n## Inimigos (id → comportamento, biomas)\n\n"
    t += tabela(
        ["id", "Comportamento", "Biomas", "Imunidades"],
        [[f"`{i['id']}`", i["comportamento"], ", ".join(i["biomas"]), ", ".join(i["imunidades"]) or "—"] for i in c.inimigos],
    )
    return t


COMPORTAMENTOS_LACAIO = {
    "corpo_a_corpo": "corpo a corpo: cerca o alvo e golpeia",
    "atirador": "atirador: fica perto do jogador e dispara virotes",
    "conjurador": "conjurador: explosão avisada no grupo mais denso",
    "espectro": "espectro: atravessa a horda sem ser tocado",
    "guardiao": "guardião: fica entre o jogador e a ameaça, atrai e empurra em área",
    "estandarte": "estandarte: não ataca; fortalece e cura os lacaios por perto",
    "devorador": "devorador: come restos para se curar e crescer",
    "explosivo": "explosivo: corre até o grupo e explode; volta depois",
    "ceifador": "ceifador: arco largo de foice; abates dão fragmentos extras",
    "lanterna": "lanterna: não luta; gera fragmentos e cura o jogador",
}
ALVOS_LACAIO = {
    "proximo": "o mais próximo",
    "elite": "o de mais vida (elites)",
    "distante": "o mais distante ao alcance (atiradores primeiro)",
    "ameaca": "o mais perto do jogador",
    "denso": "onde há mais inimigos",
}


def pagina_lacaios(c: Contexto) -> dict[str, str]:
    inv = c.invocacoes
    frag = inv["fragmentos"]
    restos = inv["restos"]
    t = cabecalho(
        "Lacaios",
        f"{len(inv['arquetipos'])} tipos de lacaio com vida e função, fragmentos de alma e restos.",
        45,
        "TESTADO",
        VERSAO_09,
    )
    t += NOTA_09
    t += (
        "Na 0.9-alpha, as invocações ganharam corpo: cada **lacaio** tem vida, armadura, alvo "
        "preferido e um comportamento próprio, e é desenhado com uma silhueta própria "
        "(`MinionArmy`, `MinionBehaviors` e `MinionRenderer`, dados em `data/invocacoes.json`). "
        "As armas de comportamento **Lacaios** mantêm um número fixo de lacaios **permanentes**; "
        "habilidades e efeitos criam lacaios **temporários**. Um lacaio permanente que cai entra "
        "numa fila e **volta sozinho** depois de alguns segundos, ou na hora, gastando fragmentos "
        f"de alma. Há um teto total de **{inv['limite_total']} lacaios** (desempenho e leitura da "
        "tela). Testes: `tests/suites/lacaios.gd`, `necropole.gd`, `matriz_de_classes.gd`.\n\n"
        "## Tipos de lacaio\n\n"
    )
    linhas = []
    for a in inv["arquetipos"]:
        extras = []
        if a.get("limite"):
            extras.append(f"no máximo {a['limite']}")
        if a.get("intocavel"):
            extras.append("intocável")
        if a.get("temporario"):
            extras.append("só temporário")
        if a.get("estado"):
            extras.append("aplica " + c.estados.get(a["estado"], {}).get("nome", a["estado"]))
        linhas.append(
            [
                a["nome"],
                a["papel"],
                COMPORTAMENTOS_LACAIO.get(a["comportamento"], a["comportamento"]),
                ALVOS_LACAIO.get(a["alvo"], a["alvo"]),
                f"{num(a['vida'])}×",
                f"{num(a['dano'])}×",
                pct(a.get("armadura", 0)).lstrip("+"),
                f"{num(a['reerguer'])} s" if a.get("reerguer") else "—",
                ", ".join(extras) or "—",
            ]
        )
    t += tabela(
        ["Lacaio", "Papel", "Comportamento", "Alvo", "Vida", "Dano", "Armadura", "Volta em", "Notas"],
        linhas,
    )
    t += (
        "\nVida e dano são multiplicadores sobre a vida e o dano da arma que chama o lacaio. "
        "Inimigos que encostam num lacaio o ferem com metade do seu dano de contato (no máximo 4 "
        "por lacaio); o **Caçador de ossos** fere 4× mais.\n\n"
        "## Fragmentos de alma\n\n"
        "Recurso da partida, separado das **Almas** da classe Necromante. Para que serve:\n\n"
        f"- **Reerguer** um lacaio caído na hora: custa {num(frag['custo_reerguer'])} fragmentos.\n"
        "- **Sacrifício** sem lacaio: a Adaga ritual gasta fragmentos para uma explosão menor.\n"
        f"- **Maré de almas**: ao chegar a {num(frag['maximo'])} fragmentos, os lacaios ganham "
        f"+{num(frag['mare_dano'] * 100)}% de dano, mais cadência e velocidade por "
        f"{num(frag['mare_duracao'])} s, e recuperam {num(frag['mare_cura'] * 100)}% da vida.\n\n"
        f"Ganho: {num(frag['abate'])} por abate, {num(frag['abate_lacaio'])} por abate de um lacaio, "
        f"{num(frag['elite'])} por elite e {num(frag['chefe'])} por chefe (só quando a build tem "
        "lacaios ou restos). A Lanterna de almas e o Ceifador geram fragmentos extras.\n\n"
        "## Restos\n\n"
        f"Com lacaios ou armas de restos na build, cada inimigo derrotado deixa **restos** no chão "
        f"por {num(restos['duracao'])} s (no máximo {restos['maximo']}), com a cor e o tamanho de "
        "quem era. Eles servem para **detonar** (Ruptura de restos), **reanimar** como revenantes "
        "temporários (Sino dos mortos) e alimentar o Carniçal. **Regra de segurança:** lacaios "
        "nunca deixam restos, então não há laço infinito de reanimação.\n\n"
        "## Regras que mudam o exército\n\n"
        "Relíquias, sinergias, únicos e subclasses podem trazer **regras** (efeito `lacaios`):\n\n"
    )
    for regra, texto in REGRAS_LACAIOS.items():
        fontes = []
        for r in c.reliquias:
            if any(e.get("regra") == regra for e in r.get("efeitos", [])):
                fontes.append(r["nome"])
        for x in c.sinergias:
            if any(e.get("regra") == regra for e in x.get("efeitos", [])):
                fontes.append("sinergia " + x["nome"])
        for u in c.equip["unicos"]:
            if any(e.get("regra") == regra for e in u.get("efeitos", [])):
                fontes.append(u["nome"])
        for k in c.classes:
            for sc in k["subclasses"]:
                if any(e.get("regra") == regra for e in sc.get("efeitos", [])):
                    fontes.append(sc["nome"])
        limpo = texto
        for chave in ("{elemento}", "{dano}", "{raio}", "{quantidade_pct}", "{poder_pct}", "{por}",
                      "{chance_pct}", "{saltos}", "{intervalo}", "{reducao_pct}", "{bonus_pct}", "{duracao}"):
            limpo = limpo.replace(chave, "X")
        t += f"- `{regra}`: {limpo} (X depende da fonte). Fontes: {', '.join(fontes) or '—'}.\n"
    t += (
        "\n## Inimigos da 0.9 e o exército\n\n"
        "- **Caçador de ossos**: corre atrás do lacaio mais próximo (até 12 m) e o fere 4× mais.\n"
        "- **Drenador de almas**: para a 2–3 m do jogador e drena 4 de vida por segundo, curando-se.\n"
        "- **Falange de lápides**: com 3 ou mais juntas, andam e batem 50% mais forte.\n"
        "- Os inimigos que passam perto do **Guardião tumular** (o lacaio) são atraídos por ele, como uma isca.\n"
        "- **Rei sem túmulo**: o Ritual drena os lacaios a até 7 m.\n"
    )
    return {"combate/lacaios.md": t}


def gerar() -> dict[Path, str]:
    c = Contexto()
    paginas: dict[str, str] = {}
    for parte in (
        pagina_classes, paginas_armas, paginas_combate, paginas_progressao, paginas_itens, paginas_mundo,
        pagina_lacaios,
    ):
        paginas.update(parte(c))
    saida = {RAIZ / "wiki-src" / k: v for k, v in paginas.items()}
    saida[RAIZ / "docs" / "design" / "catalogos" / "40-expansao-dados.md"] = catalogo_tecnico(c)
    return saida


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--verificar", action="store_true", help="só confere, sem escrever")
    args = parser.parse_args()
    arquivos = gerar()
    desatualizados = []
    for caminho, texto in sorted(arquivos.items()):
        atual = caminho.read_text(encoding="utf-8") if caminho.exists() else None
        if atual == texto:
            continue
        desatualizados.append(caminho.relative_to(RAIZ))
        if not args.verificar:
            caminho.parent.mkdir(parents=True, exist_ok=True)
            caminho.write_text(texto, encoding="utf-8")
    if args.verificar and desatualizados:
        print("Catálogos desatualizados (rode tools/catalogo/gerar_catalogos.py):")
        for d in desatualizados:
            print(f"  {d}")
        return 1
    print(f"Catálogos: {len(arquivos)} arquivos, {len(desatualizados)} {'desatualizados' if args.verificar else 'atualizados'}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
