#!/usr/bin/env python3
"""Verificação automática de dependências e licenças (0.11-alpha).

Confere o repositório contra o manifesto `data/licencas.json` (a mesma fonte da tela
Licenças do jogo) e contra o registro `docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md`.

O que é verificado:
  1. Addons em `addons/` (o lugar dos plugins do Godot): cada um precisa estar em
     "componentes" do manifesto, com licença, origem, versão, uso comercial e atribuição,
     e ter um arquivo de licença na pasta.
  2. Código nativo e C#: arquivos .gdextension, bibliotecas (.so, .dll, .dylib, .wasm,
     .framework) e .cs/.csproj/.sln no projeto do jogo. A exportação Web não aceita
     GDExtension (`extensions_support=false`); qualquer um precisa estar declarado.
  3. Plugins ativados e autoloads no `project.godot` que apontem para `addons/`.
  4. Arquivos de mídia (imagens, sons, fontes, modelos): cada um precisa de origem
     registrada ("recursos_proprios" ou dentro da pasta de um componente). Um arquivo sem
     origem vai para REVISÃO MANUAL: a ferramenta não adivinha de onde ele veio.
  5. Ferramentas de desenvolvimento: os pacotes fixados em `requirements-ci.txt` e
     `tools/e2e/package.json` precisam ser exatamente os do manifesto (nome e versão).
     Pacote novo, removido ou com outra versão é uma mudança no conjunto de dependências.
  6. Protótipos (`prototipos/<nome>/preparar.sh`): repositório e commit fixados precisam
     estar no manifesto e no registro de ferramentas.
  7. Versão do Godot: a do manifesto, a do workflow e a do `project.godot` batem.
  8. Exportação: `extensions_support` e `thread_support` continuam desligados; ligar é uma
     decisão de arquitetura que precisa de registro.

Resultado:
  ERRO            bloqueia (código de saída 1);
  REVISÃO MANUAL  bloqueia até alguém conferir a origem e registrar (código de saída 1);
  AVISO           não bloqueia (ex.: entrada do manifesto que não existe mais).

Esta verificação NÃO garante conformidade legal: ela só garante que nada entra sem passar
pelo registro. Quem lê a licença e decide é uma pessoa (ver o procedimento no registro).

Uso:
  python3 tools/licencas/verificar_dependencias.py            (relatório em texto)
  python3 tools/licencas/verificar_dependencias.py --json     (relatório estruturado)
  python3 tools/licencas/verificar_dependencias.py --raiz DIR (outro diretório, nos testes)
"""

from __future__ import annotations

import argparse
import fnmatch
import json
import os
import re
import subprocess
import sys
from dataclasses import dataclass, field

MANIFESTO = "data/licencas.json"
REGISTRO = "docs/ferramentas/REGISTRO_DE_FERRAMENTAS.md"
WORKFLOW = ".github/workflows/publicar.yml"

MIDIA = {
    ".png", ".jpg", ".jpeg", ".webp", ".svg", ".bmp", ".tga", ".exr", ".hdr", ".ktx",
    ".ogg", ".wav", ".mp3", ".flac",
    ".ttf", ".otf", ".woff", ".woff2", ".fnt",
    ".glb", ".gltf", ".fbx", ".obj", ".blend", ".dae",
}
NATIVO = {".gdextension", ".so", ".dll", ".dylib", ".wasm", ".framework", ".xcframework"}
CSHARP = {".cs", ".csproj", ".sln"}
LICENCA_ARQUIVOS = ("license", "licence", "copying", "licenca")
CAMPOS_COMPONENTE = ("nome", "pasta", "versao", "licenca", "origem", "uso_comercial", "atribuicao")
ATRIBUICOES = ("obrigatoria", "nao_exigida")
IGNORAR_PASTAS = {".git", ".godot", "node_modules", "build", "__pycache__", ".import"}


@dataclass
class Relatorio:
    erros: list = field(default_factory=list)
    revisao: list = field(default_factory=list)
    avisos: list = field(default_factory=list)
    resumo: dict = field(default_factory=dict)

    def erro(self, msg: str) -> None:
        self.erros.append(msg)

    def revisar(self, msg: str) -> None:
        self.revisao.append(msg)

    def avisar(self, msg: str) -> None:
        self.avisos.append(msg)

    @property
    def aprovado(self) -> bool:
        return not self.erros and not self.revisao

    def como_dict(self) -> dict:
        return {
            "aprovado": self.aprovado,
            "erros": self.erros,
            "revisao_manual": self.revisao,
            "avisos": self.avisos,
            "resumo": self.resumo,
        }


def listar_arquivos(raiz: str) -> list[str]:
    """Arquivos do projeto (caminhos relativos com "/"), respeitando o .gitignore quando há git."""
    try:
        saida = subprocess.run(
            ["git", "-C", raiz, "ls-files", "-co", "--exclude-standard"],
            check=True, capture_output=True, text=True,
        ).stdout
        arquivos = [linha for linha in saida.splitlines() if linha]
        if arquivos:
            return sorted(set(arquivos))
    except (OSError, subprocess.CalledProcessError):
        pass
    arquivos = []
    for pasta, subpastas, nomes in os.walk(raiz):
        subpastas[:] = [d for d in subpastas if d not in IGNORAR_PASTAS]
        for nome in nomes:
            caminho = os.path.relpath(os.path.join(pasta, nome), raiz)
            arquivos.append(caminho.replace(os.sep, "/"))
    return sorted(arquivos)


def pastas_fora_do_jogo(raiz: str, arquivos: list[str]) -> list[str]:
    """Pastas com .gdignore: o Godot não as importa, então não vão no jogo."""
    return sorted(os.path.dirname(a) for a in arquivos if os.path.basename(a) == ".gdignore")


def dentro(caminho: str, pastas: list[str]) -> bool:
    return any(p == "" or caminho == p or caminho.startswith(p + "/") for p in pastas)


def ler_json(raiz: str, caminho: str, rel: Relatorio) -> dict:
    try:
        with open(os.path.join(raiz, caminho), encoding="utf-8") as f:
            dados = json.load(f)
    except FileNotFoundError:
        rel.erro(f"{caminho}: arquivo não encontrado.")
        return {}
    except json.JSONDecodeError as e:
        rel.erro(f"{caminho}: JSON inválido ({e}).")
        return {}
    return dados if isinstance(dados, dict) else {}


def ler_texto(raiz: str, caminho: str) -> str:
    try:
        with open(os.path.join(raiz, caminho), encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        return ""


# --------------------------------------------------------------------------- verificações


def verificar_componentes(raiz, arquivos, manifesto, registro, rel) -> None:
    componentes = manifesto.get("componentes", [])
    pastas_registradas = {}
    for c in componentes:
        nome = c.get("nome", "?")
        faltam = [k for k in CAMPOS_COMPONENTE if c.get(k) in (None, "")]
        if faltam:
            rel.erro(f"Componente '{nome}': faltam os campos {', '.join(faltam)} no manifesto.")
        if c.get("uso_comercial") is False:
            rel.erro(f"Componente '{nome}': a licença não permite uso comercial.")
        atribuicao = c.get("atribuicao")
        if atribuicao not in ATRIBUICOES:
            rel.erro(
                f"Componente '{nome}': 'atribuicao' deve ser {' ou '.join(ATRIBUICOES)} "
                f"(está {atribuicao!r})."
            )
        elif atribuicao == "obrigatoria" and not str(c.get("aviso", "")).strip():
            rel.erro(
                f"Componente '{nome}': a licença exige atribuição, mas falta o campo 'aviso' "
                "(texto mostrado na tela Licenças)."
            )
        pasta = str(c.get("pasta", "")).strip("/")
        if pasta:
            pastas_registradas[pasta] = nome
            na_pasta = [a for a in arquivos if a.startswith(pasta + "/")]
            if not na_pasta:
                rel.avisar(f"Componente '{nome}': a pasta {pasta}/ não existe (entrada antiga?).")
            elif not any(
                os.path.basename(a).lower().startswith(LICENCA_ARQUIVOS) for a in na_pasta
            ):
                rel.erro(f"Componente '{nome}': nenhum arquivo de licença em {pasta}/.")
        origem = str(c.get("origem", ""))
        if origem and origem not in registro:
            rel.erro(
                f"Componente '{nome}': a origem {origem} não está em {REGISTRO}. "
                "Registre a decisão antes de usar."
            )
    addons = sorted({a.split("/")[1] for a in arquivos if a.startswith("addons/") and a.count("/") >= 2})
    for addon in addons:
        if f"addons/{addon}" not in pastas_registradas:
            rel.erro(
                f"addons/{addon}/: addon sem registro em {MANIFESTO} ('componentes'). "
                "Siga o procedimento do registro de ferramentas antes de adicionar."
            )
    rel.resumo["componentes"] = len(componentes)
    rel.resumo["addons"] = len(addons)
    return pastas_registradas


def verificar_codigo_nativo(arquivos, ignoradas, pastas_registradas, manifesto, rel) -> None:
    nativos = {c.get("pasta", "").strip("/") for c in manifesto.get("componentes", []) if c.get("codigo_nativo")}
    encontrados = 0
    for a in arquivos:
        if dentro(a, ignoradas):
            continue
        ext = os.path.splitext(a)[1].lower()
        if ext in NATIVO or ext in CSHARP:
            encontrados += 1
            tipo = "código nativo (GDExtension)" if ext in NATIVO else "C#"
            if dentro(a, sorted(nativos)):
                continue
            rel.erro(
                f"{a}: {tipo} no projeto do jogo. A exportação Web está sem GDExtension e sem C#; "
                "declare 'codigo_nativo' no componente e registre a decisão de arquitetura."
            )
    rel.resumo["arquivos_nativos_ou_csharp"] = encontrados


def verificar_project_godot(raiz, pastas_registradas, rel) -> None:
    texto = ler_texto(raiz, "project.godot")
    if not texto:
        rel.erro("project.godot não encontrado.")
        return
    caminhos = re.findall(r'res://(addons/[^/"]+)', texto)
    for pasta in sorted(set(caminhos)):
        if pasta not in pastas_registradas:
            rel.erro(f"project.godot usa {pasta}/ (plugin ou autoload) sem registro no manifesto.")
    secao = re.search(r"^\[editor_plugins\](.*?)(^\[|\Z)", texto, re.S | re.M)
    if secao and "addons/" not in secao.group(1):
        rel.avisar("project.godot tem a seção [editor_plugins] sem plugins.")


def verificar_midia(arquivos, ignoradas, pastas_registradas, manifesto, rel) -> None:
    padroes = [str(r.get("caminho", "")) for r in manifesto.get("recursos_proprios", [])]
    usados = set()
    total = 0
    for a in arquivos:
        if os.path.splitext(a)[1].lower() not in MIDIA:
            continue
        if a.startswith("prototipos/") and "/addons/" in a:
            continue  # baixado pelo preparar.sh (fora do git)
        total += 1
        if dentro(a, list(pastas_registradas)):
            continue
        casou = [p for p in padroes if p and fnmatch.fnmatch(a, p)]
        if casou:
            usados.update(casou)
            continue
        onde = "fora do jogo" if dentro(a, ignoradas) else "vai no jogo"
        rel.revisar(
            f"{a} ({onde}): arquivo de mídia sem origem registrada. Confira a autoria e a licença "
            f"e registre em {MANIFESTO} ('recursos_proprios' ou um componente)."
        )
    for p in padroes:
        if p and p not in usados:
            rel.avisar(f"Recurso próprio '{p}' não corresponde a nenhum arquivo (entrada antiga?).")
    rel.resumo["arquivos_de_midia"] = total


def _requisitos(raiz: str) -> dict:
    pacotes = {}
    for linha in ler_texto(raiz, "requirements-ci.txt").splitlines():
        linha = linha.split("#", 1)[0].strip()
        if not linha:
            continue
        nome, _, versao = linha.partition("==")
        pacotes[("requirements-ci.txt", nome.strip().lower())] = versao.strip() or "(sem versão fixa)"
    return pacotes


def _pacotes_npm(raiz: str, rel: Relatorio) -> dict:
    pacotes = {}
    caminho = "tools/e2e/package.json"
    if not os.path.exists(os.path.join(raiz, caminho)):
        return pacotes
    dados = ler_json(raiz, caminho, rel)
    for chave in ("dependencies", "devDependencies"):
        for nome, versao in (dados.get(chave) or {}).items():
            pacotes[(caminho, nome.lower())] = str(versao)
    return pacotes


def verificar_ferramentas(raiz, manifesto, rel) -> None:
    reais = _requisitos(raiz)
    reais.update(_pacotes_npm(raiz, rel))
    declaradas = {}
    for f in manifesto.get("ferramentas_desenvolvimento", []):
        chave = (str(f.get("manifesto", "")), str(f.get("pacote", "")).lower())
        declaradas[chave] = str(f.get("versao", ""))
        if not f.get("licenca"):
            rel.erro(f"Ferramenta '{f.get('nome', chave[1])}': sem licença no manifesto.")
        elif re.search(r"\b(A?GPL|LGPL|SSPL)\b", str(f.get("licenca"))):
            rel.avisar(
                f"Ferramenta '{f.get('nome')}': licença {f.get('licenca')} (copyleft). "
                "Tudo bem para ferramenta de CI, nunca para o jogo."
            )
    for chave, versao in sorted(reais.items()):
        if chave not in declaradas:
            rel.erro(
                f"{chave[0]}: pacote novo '{chave[1]}' ({versao}) sem registro em {MANIFESTO} "
                "('ferramentas_desenvolvimento')."
            )
        elif declaradas[chave] != versao:
            rel.erro(
                f"{chave[0]}: '{chave[1]}' mudou de versão ({declaradas[chave]} no manifesto, "
                f"{versao} no arquivo). Confira a licença da versão nova e atualize o manifesto."
            )
    for chave in sorted(declaradas):
        if chave not in reais:
            rel.erro(f"{MANIFESTO}: '{chave[1]}' está no manifesto, mas não em {chave[0]}.")
    rel.resumo["ferramentas_desenvolvimento"] = len(reais)


def verificar_prototipos(raiz, arquivos, manifesto, registro, rel) -> None:
    declarados = {str(p.get("pasta", "")).strip("/"): p for p in manifesto.get("prototipos", [])}
    scripts = [a for a in arquivos if re.fullmatch(r"prototipos/[^/]+/preparar\.sh", a)]
    for script in scripts:
        pasta = os.path.dirname(script)
        texto = ler_texto(raiz, script)
        repo = re.search(r'REPO="([^"]+)"', texto)
        commit = re.search(r'COMMIT="([0-9a-f]{7,40})"', texto)
        p = declarados.get(pasta)
        if p is None:
            rel.erro(f"{script}: protótipo sem registro em {MANIFESTO} ('prototipos').")
            continue
        if repo is None or commit is None:
            rel.revisar(f"{script}: não achei REPO=\"...\" e COMMIT=\"...\" fixos. Confira à mão.")
            continue
        if repo.group(1).rstrip("/") != str(p.get("repositorio", "")).rstrip("/"):
            rel.erro(f"{script}: repositório {repo.group(1)} diferente do manifesto.")
        if commit.group(1) != p.get("commit"):
            rel.erro(
                f"{script}: commit {commit.group(1)} diferente do manifesto ({p.get('commit')}). "
                "Atualizar um addon exige novo protótipo e registro."
            )
        if repo.group(1).rstrip("/") not in registro:
            rel.erro(f"{script}: o repositório {repo.group(1)} não está em {REGISTRO}.")
        if commit.group(1)[:7] not in registro:
            rel.erro(f"{script}: o commit {commit.group(1)[:7]} não está em {REGISTRO}.")
    for pasta in declarados:
        if not any(a.startswith(pasta + "/") for a in arquivos):
            rel.avisar(f"Protótipo '{pasta}' está no manifesto, mas a pasta não existe.")
    rel.resumo["prototipos"] = len(scripts)


def verificar_motor(raiz, manifesto, rel) -> None:
    versao = str(manifesto.get("motor", {}).get("versao", ""))
    if not versao:
        rel.erro(f"{MANIFESTO}: falta a versão do motor.")
        return
    workflow = ler_texto(raiz, WORKFLOW)
    achada = re.search(r'GODOT_VERSION:\s*"([^"]+)"', workflow)
    if workflow and (achada is None or achada.group(1) != versao):
        rel.erro(
            f"{WORKFLOW}: GODOT_VERSION {achada.group(1) if achada else '(ausente)'} diferente "
            f"do manifesto ({versao})."
        )
    menor = ".".join(versao.split(".")[:2])
    if f'"{menor}"' not in ler_texto(raiz, "project.godot"):
        rel.erro(f"project.godot não declara a versão {menor} do motor (config/features).")
    rel.resumo["motor"] = versao


def verificar_exportacao(raiz, rel) -> None:
    texto = ler_texto(raiz, "export_presets.cfg")
    for opcao in ("extensions_support", "thread_support"):
        if re.search(rf"variant/{opcao}=true", texto):
            rel.erro(
                f"export_presets.cfg: variant/{opcao}=true. Ligar isso muda a arquitetura da "
                "exportação Web e exige protótipo e decisão registrada."
            )


def verificar(raiz: str) -> Relatorio:
    rel = Relatorio()
    manifesto = ler_json(raiz, MANIFESTO, rel)
    registro = ler_texto(raiz, REGISTRO)
    if not registro:
        rel.erro(f"{REGISTRO} não encontrado.")
    arquivos = listar_arquivos(raiz)
    ignoradas = pastas_fora_do_jogo(raiz, arquivos)
    pastas = verificar_componentes(raiz, arquivos, manifesto, registro, rel) or {}
    verificar_codigo_nativo(arquivos, ignoradas, pastas, manifesto, rel)
    verificar_project_godot(raiz, pastas, rel)
    verificar_midia(arquivos, ignoradas, pastas, manifesto, rel)
    verificar_ferramentas(raiz, manifesto, rel)
    verificar_prototipos(raiz, arquivos, manifesto, registro, rel)
    verificar_motor(raiz, manifesto, rel)
    verificar_exportacao(raiz, rel)
    rel.resumo["arquivos_analisados"] = len(arquivos)
    return rel


def imprimir(rel: Relatorio) -> None:
    for titulo, itens in (("ERRO", rel.erros), ("REVISÃO MANUAL", rel.revisao), ("AVISO", rel.avisos)):
        for item in itens:
            print(f"[{titulo}] {item}")
    r = rel.resumo
    print(
        f"== Dependências: motor Godot {r.get('motor', '?')}, {r.get('componentes', 0)} componente(s) "
        f"de terceiros no jogo, {r.get('addons', 0)} addon(s), {r.get('ferramentas_desenvolvimento', 0)} "
        f"pacote(s) de desenvolvimento, {r.get('prototipos', 0)} protótipo(s), "
        f"{r.get('arquivos_de_midia', 0)} arquivo(s) de mídia, {r.get('arquivos_analisados', 0)} arquivos."
    )
    if rel.aprovado:
        print(f"== OK: tudo registrado ({len(rel.avisos)} aviso(s)).")
    else:
        print(
            f"== FALHOU: {len(rel.erros)} erro(s) e {len(rel.revisao)} item(ns) para revisão manual. "
            f"Veja o procedimento em {REGISTRO}."
        )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--raiz", default=os.path.join(os.path.dirname(__file__), "..", ".."))
    parser.add_argument("--json", action="store_true", help="relatório em JSON")
    args = parser.parse_args(argv)
    rel = verificar(os.path.abspath(args.raiz))
    if args.json:
        print(json.dumps(rel.como_dict(), ensure_ascii=False, indent=2))
    else:
        imprimir(rel)
    return 0 if rel.aprovado else 1


if __name__ == "__main__":
    sys.exit(main())
