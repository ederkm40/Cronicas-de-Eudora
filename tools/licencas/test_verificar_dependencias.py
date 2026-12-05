#!/usr/bin/env python3
"""Testes da verificação de dependências (tools/licencas/verificar_dependencias.py).

Cada teste monta um projeto mínimo numa pasta temporária (sem git: a verificação percorre as
pastas) e confere o que é aprovado, o que é erro e o que vai para revisão manual. O último
teste roda a verificação no repositório de verdade.

Uso: python3 tools/licencas/test_verificar_dependencias.py -v
"""

import copy
import io
import json
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import verificar_dependencias as vd  # noqa: E402

RAIZ_REAL = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

MANIFESTO_BASE = {
    "versao": 1,
    "jogo": {"nome": "Teste"},
    "motor": {"nome": "Godot Engine", "versao": "4.7.2", "licenca": "MIT"},
    "componentes": [],
    "recursos_proprios": [{"caminho": "icon.svg"}],
    "ferramentas_desenvolvimento": [
        {"nome": "gdtoolkit", "pacote": "gdtoolkit", "versao": "4.5.0", "licenca": "MIT",
         "manifesto": "requirements-ci.txt"},
        {"nome": "Playwright", "pacote": "@playwright/test", "versao": "1.65.1",
         "licenca": "Apache-2.0", "manifesto": "tools/e2e/package.json"},
    ],
    "prototipos": [],
}
REGISTRO = "# Registro\n\nhttps://github.com/autor/addon-bom `abc1234`\n"
COMPONENTE = {
    "nome": "Addon bom", "pasta": "addons/bom", "versao": "1.0", "licenca": "MIT",
    "origem": "https://github.com/autor/addon-bom", "uso_comercial": True,
    "atribuicao": "obrigatoria", "aviso": "Addon bom, (c) Autor, licença MIT.",
}


class Projeto:
    """Projeto falso numa pasta temporária."""

    def __init__(self, raiz: str):
        self.raiz = raiz
        self.manifesto = copy.deepcopy(MANIFESTO_BASE)
        self.escrever("project.godot", 'config/features=PackedStringArray("4.7", "GL Compatibility")\n')
        self.escrever(".github/workflows/publicar.yml", 'env:\n  GODOT_VERSION: "4.7.2"\n')
        self.escrever("export_presets.cfg", "variant/extensions_support=false\nvariant/thread_support=false\n")
        self.escrever("requirements-ci.txt", "# ferramentas\ngdtoolkit==4.5.0\n")
        self.escrever(
            "tools/e2e/package.json",
            json.dumps({"devDependencies": {"@playwright/test": "1.65.1"}}),
        )
        self.escrever("icon.svg", "<svg/>")
        self.escrever("scripts/main.gd", "extends Node\n")
        self.escrever(vd.REGISTRO, REGISTRO)
        self.salvar_manifesto()

    def escrever(self, caminho: str, texto: str) -> None:
        completo = os.path.join(self.raiz, caminho)
        os.makedirs(os.path.dirname(completo), exist_ok=True)
        with open(completo, "w", encoding="utf-8") as f:
            f.write(texto)

    def salvar_manifesto(self) -> None:
        self.escrever(vd.MANIFESTO, json.dumps(self.manifesto, ensure_ascii=False))

    def verificar(self) -> vd.Relatorio:
        return vd.verificar(self.raiz)


class VerificacaoDeDependencias(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.p = Projeto(self._tmp.name)

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def assertTem(self, lista: list, trecho: str) -> None:
        self.assertTrue(any(trecho in item for item in lista), f"'{trecho}' não está em {lista}")

    def test_projeto_limpo_aprovado(self):
        rel = self.p.verificar()
        self.assertTrue(rel.aprovado, rel.como_dict())
        self.assertEqual(rel.resumo["motor"], "4.7.2")

    def test_addon_sem_registro_e_erro(self):
        self.p.escrever("addons/novo/plugin.cfg", "[plugin]\n")
        rel = self.p.verificar()
        self.assertFalse(rel.aprovado)
        self.assertTem(rel.erros, "addons/novo/: addon sem registro")

    def test_addon_registrado_com_licenca_aprovado(self):
        self.p.escrever("addons/bom/plugin.cfg", "[plugin]\n")
        self.p.escrever("addons/bom/LICENSE.md", "MIT")
        self.p.manifesto["componentes"] = [dict(COMPONENTE)]
        self.p.salvar_manifesto()
        rel = self.p.verificar()
        self.assertTrue(rel.aprovado, rel.como_dict())

    def test_addon_sem_arquivo_de_licenca_e_erro(self):
        self.p.escrever("addons/bom/plugin.cfg", "[plugin]\n")
        self.p.manifesto["componentes"] = [dict(COMPONENTE)]
        self.p.salvar_manifesto()
        self.assertTem(self.p.verificar().erros, "nenhum arquivo de licença")

    def test_atribuicao_obrigatoria_sem_aviso_e_erro(self):
        self.p.escrever("addons/bom/LICENSE", "MIT")
        componente = dict(COMPONENTE)
        componente["aviso"] = ""
        self.p.manifesto["componentes"] = [componente]
        self.p.salvar_manifesto()
        self.assertTem(self.p.verificar().erros, "exige atribuição")

    def test_campos_e_atribuicao_ausentes_sao_erro(self):
        self.p.escrever("addons/bom/LICENSE", "MIT")
        componente = dict(COMPONENTE)
        del componente["licenca"]
        del componente["atribuicao"]
        self.p.manifesto["componentes"] = [componente]
        self.p.salvar_manifesto()
        erros = self.p.verificar().erros
        self.assertTem(erros, "faltam os campos licenca, atribuicao")
        self.assertTem(erros, "'atribuicao' deve ser")

    def test_sem_uso_comercial_e_origem_fora_do_registro(self):
        self.p.escrever("addons/bom/LICENSE", "x")
        componente = dict(COMPONENTE, uso_comercial=False, origem="https://exemplo.org/x")
        self.p.manifesto["componentes"] = [componente]
        self.p.salvar_manifesto()
        erros = self.p.verificar().erros
        self.assertTem(erros, "não permite uso comercial")
        self.assertTem(erros, "não está em docs/ferramentas")

    def test_codigo_nativo_e_csharp_sao_erro(self):
        self.p.escrever("addons/x/x.gdextension", "[configuration]\n")
        self.p.escrever("scripts/Coisa.cs", "class Coisa {}")
        erros = self.p.verificar().erros
        self.assertTem(erros, "addons/x/x.gdextension: código nativo")
        self.assertTem(erros, "scripts/Coisa.cs: C#")

    def test_codigo_nativo_em_pasta_fora_do_jogo_e_ignorado(self):
        self.p.escrever("prototipos/.gdignore", "")
        self.p.escrever("prototipos/teste/Algo.cs", "")
        rel = self.p.verificar()
        self.assertFalse(any("Algo.cs" in e for e in rel.erros), rel.erros)

    def test_midia_sem_origem_vai_para_revisao_manual(self):
        self.p.escrever("assets/fonte.ttf", "x")
        self.p.escrever("docs/.gdignore", "")
        self.p.escrever("docs/foto.png", "x")
        rel = self.p.verificar()
        self.assertFalse(rel.aprovado)
        self.assertTem(rel.revisao, "assets/fonte.ttf (vai no jogo)")
        self.assertTem(rel.revisao, "docs/foto.png (fora do jogo)")

    def test_recurso_proprio_antigo_e_aviso(self):
        self.p.manifesto["recursos_proprios"].append({"caminho": "sumiu.png"})
        self.p.salvar_manifesto()
        rel = self.p.verificar()
        self.assertTrue(rel.aprovado)
        self.assertTem(rel.avisos, "'sumiu.png' não corresponde")

    def test_mudanca_nas_ferramentas_e_erro(self):
        self.p.escrever("requirements-ci.txt", "gdtoolkit==4.6.0\nnovo-pacote==1.0\n")
        erros = self.p.verificar().erros
        self.assertTem(erros, "'gdtoolkit' mudou de versão (4.5.0 no manifesto, 4.6.0")
        self.assertTem(erros, "pacote novo 'novo-pacote'")
        self.p.escrever("requirements-ci.txt", "")
        self.assertTem(self.p.verificar().erros, "'gdtoolkit' está no manifesto, mas não")

    def test_plugin_no_project_godot_sem_registro_e_erro(self):
        self.p.escrever(
            "project.godot",
            'config/features=PackedStringArray("4.7")\n[autoload]\nX="*res://addons/x/x.gd"\n',
        )
        self.assertTem(self.p.verificar().erros, "project.godot usa addons/x/")

    def test_prototipo_precisa_de_registro_e_commit_igual(self):
        script = 'REPO="https://github.com/autor/addon-bom"\nCOMMIT="abc1234def"\n'
        self.p.escrever("prototipos/bom/preparar.sh", script)
        self.assertTem(self.p.verificar().erros, "protótipo sem registro")
        self.p.manifesto["prototipos"] = [{
            "pasta": "prototipos/bom", "repositorio": "https://github.com/autor/addon-bom",
            "commit": "abc1234def", "licenca": "MIT",
        }]
        self.p.salvar_manifesto()
        self.assertTrue(self.p.verificar().aprovado)
        self.p.escrever("prototipos/bom/preparar.sh", script.replace("abc1234def", "fff9999aaa"))
        erros = self.p.verificar().erros
        self.assertTem(erros, "commit fff9999aaa diferente do manifesto")
        self.assertTem(erros, "o commit fff9999 não está em docs/ferramentas")

    def test_versao_do_motor_e_exportacao(self):
        self.p.escrever(".github/workflows/publicar.yml", 'GODOT_VERSION: "4.8.0"\n')
        self.p.escrever("export_presets.cfg", "variant/extensions_support=true\n")
        erros = self.p.verificar().erros
        self.assertTem(erros, "GODOT_VERSION 4.8.0 diferente do manifesto")
        self.assertTem(erros, "variant/extensions_support=true")

    def test_saida_json_e_codigo_de_saida(self):
        self.p.escrever("addons/novo/plugin.cfg", "")
        saida = io.StringIO()
        with redirect_stdout(saida):
            codigo = vd.main(["--raiz", self.p.raiz, "--json"])
        dados = json.loads(saida.getvalue())
        self.assertEqual(codigo, 1)
        self.assertFalse(dados["aprovado"])
        self.assertTrue(dados["erros"])

    def test_repositorio_real_aprovado(self):
        rel = vd.verificar(RAIZ_REAL)
        self.assertTrue(rel.aprovado, json.dumps(rel.como_dict(), ensure_ascii=False, indent=1))
        self.assertEqual(rel.resumo["addons"], 0)


if __name__ == "__main__":
    unittest.main()
