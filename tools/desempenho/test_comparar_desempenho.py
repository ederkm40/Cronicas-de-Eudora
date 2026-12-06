#!/usr/bin/env python3
"""Testes da comparação de desempenho (tools/desempenho/comparar_desempenho.py).

Uso: python3 tools/desempenho/test_comparar_desempenho.py -v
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
import comparar_desempenho as cd  # noqa: E402

MEDICAO = {
    "versao": 1,
    "cenario": {"horda_alvo": 240},
    "ambiente": {"placa": "llvmpipe", "renderizador": "gl_compatibility", "build": "release",
                 "web": True, "janela": [1366, 768], "godot": "4.7.2", "area_logica": [1529, 860],
                 "cpu": "AMD EPYC 7763 64-Core Processor", "processadores": 4, "calibracao_ms": 40.0},
    "memoria": {},
    "resultado": {
        "fps_medio": 30.0, "fps_1pct_baixo": 22.0, "quadro_ms_medio": 33.3, "quadro_ms_p50": 33.0,
        "quadro_ms_p95": 40.0, "quadro_ms_p99": 45.0,
        "draw_calls_mediana": 100.0, "draw_calls_max": 110.0, "objetos_mediana": 400.0,
        "primitivas_mediana": 80000.0, "inimigos_mediana": 238.0, "lacaios_mediana": 20.0,
        "entidades_mediana": 450.0, "efeitos_mediana": 12.0, "cv_quadro": 0.05, "estavel": True,
    },
}


class ComparacaoDeDesempenho(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.pasta = self._tmp.name
        self.gravar("computador", MEDICAO)
        self.base = cd.criar_linha_de_base(self.pasta, "teste")

    def tearDown(self):
        self._tmp.cleanup()

    def gravar(self, perfil, dados):
        with open(os.path.join(self.pasta, perfil + ".json"), "w", encoding="utf-8") as f:
            json.dump(dados, f)

    def medir(self, **mudancas):
        dados = copy.deepcopy(MEDICAO)
        for chave, valor in mudancas.items():
            if chave in dados["ambiente"]:
                dados["ambiente"][chave] = valor
            else:
                dados["resultado"][chave] = valor
        return cd.comparar(self.base, {"computador": dados})

    def niveis(self, comparacao, metrica):
        return [i["nivel"] for i in comparacao["itens"] if i["metrica"] == metrica]

    def test_igual_a_base_aprovado_sem_avisos(self):
        c = self.medir()
        self.assertTrue(c["aprovado"])
        self.assertEqual(c["avisos"], 0)

    def test_draw_calls_aviso_e_falha(self):
        self.assertEqual(self.niveis(self.medir(draw_calls_mediana=115.0), "draw_calls_mediana"), ["AVISO"])
        c = self.medir(draw_calls_mediana=130.0)
        self.assertEqual(self.niveis(c, "draw_calls_mediana"), ["FALHA"])
        self.assertFalse(c["aprovado"])

    def test_tempo_pior_estavel_mesmo_ambiente_falha(self):
        c = self.medir(quadro_ms_p95=61.0)
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["FALHA"])
        self.assertEqual(self.niveis(self.medir(quadro_ms_p95=52.0), "quadro_ms_p95"), ["AVISO"])

    def test_fps_menor_e_pior(self):
        self.assertEqual(self.niveis(self.medir(fps_medio=14.0), "fps_medio"), ["FALHA"])
        self.assertEqual(self.niveis(self.medir(fps_medio=60.0), "fps_medio"), ["MELHORA"])

    def test_instavel_nunca_falha_por_tempo(self):
        c = self.medir(quadro_ms_p95=80.0, estavel=False, cv_quadro=0.3)
        self.assertTrue(c["aprovado"])
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["INCONCLUSIVO"])
        self.assertEqual(self.niveis(c, "estabilidade"), ["INCONCLUSIVO"])
        self.assertEqual(c["avisos"], 0)

    def test_outro_ambiente_nao_comparavel(self):
        c = self.medir(quadro_ms_p95=80.0, placa="Outra placa")
        self.assertTrue(c["aprovado"])
        self.assertEqual(self.niveis(c, "ambiente"), ["INCONCLUSIVO"])
        item = [i for i in c["itens"] if i["metrica"] == "quadro_ms_p95"][0]
        self.assertEqual(item["nivel"], "INCONCLUSIVO")
        self.assertIn("não comparável", item["motivo"])

    def test_outra_cpu_ou_calibracao_distante_inconclusivo(self):
        # Mesma placa (llvmpipe), mas outra máquina: o CI do GitHub muda de máquina entre rodadas.
        c = self.medir(quadro_ms_p95=80.0, cpu="Intel Xeon Platinum 8370C")
        self.assertTrue(c["aprovado"])
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["INCONCLUSIVO"])
        c = self.medir(quadro_ms_p95=80.0, calibracao_ms=52.0)  # +30%: outra máquina, na prática
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["INCONCLUSIVO"])
        self.assertTrue(any("calibração" in i["motivo"] for i in c["itens"] if i["metrica"] == "ambiente"))
        c = self.medir(quadro_ms_p95=61.0, calibracao_ms=44.0)  # +10%: dentro da tolerância
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["FALHA"])

    def test_linha_de_base_sem_cpu_registrada_inconclusivo(self):
        # Linhas de base da 0.11 não registravam a CPU: os tempos não são comparáveis.
        for chave in ("cpu", "processadores", "calibracao_ms"):
            del self.base["perfis"]["computador"]["ambiente"][chave]
        c = self.medir(quadro_ms_p95=80.0)
        self.assertTrue(c["aprovado"])
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["INCONCLUSIVO"])
        self.assertEqual(self.niveis(c, "draw_calls_mediana"), ["OK"])  # contagens continuam valendo

    def test_dentro_do_ruido_e_melhora(self):
        self.assertEqual(self.niveis(self.medir(quadro_ms_p95=41.5), "quadro_ms_p95"), ["OK"])
        self.assertEqual(self.niveis(self.medir(quadro_ms_p95=30.0), "quadro_ms_p95"), ["MELHORA"])
        # Com CV alto (mas estável), a faixa de ruído cresce: 2·√(0,05² + 0,12²) ≈ 26%.
        c = self.medir(quadro_ms_p95=48.0, cv_quadro=0.12)
        self.assertEqual(self.niveis(c, "quadro_ms_p95"), ["OK"])

    def test_classificar_tempo_direto(self):
        base = {"quadro_ms_p50": 10.0, "cv_quadro": 0.02, "estavel": True}
        atual = {"quadro_ms_p50": 16.0, "cv_quadro": 0.02, "estavel": True}
        self.assertEqual(cd.classificar_tempo(base, atual, "quadro_ms_p50", True, True)["nivel"], "FALHA")
        self.assertEqual(cd.classificar_tempo(base, atual, "quadro_ms_p50", True, False)["nivel"], "INCONCLUSIVO")
        self.assertEqual(cd.classificar_tempo(base, {}, "quadro_ms_p50", True, True)["nivel"], "INCONCLUSIVO")

    def test_horda_pequena_invalida_a_medicao(self):
        c = self.medir(inimigos_mediana=150.0)
        self.assertFalse(c["aprovado"])
        self.assertEqual(self.niveis(c, "inimigos_mediana"), ["FALHA"])

    def test_formato_ausente_e_formato_novo(self):
        c = cd.comparar(self.base, {})
        self.assertFalse(c["aprovado"])
        c = cd.comparar(self.base, {"computador": MEDICAO, "celular-retrato": MEDICAO})
        self.assertTrue(c["aprovado"])
        self.assertEqual(self.niveis(c, "linha de base"), ["AVISO"])

    def test_pasta_com_linha_de_base_e_comparacao(self):
        # No CI a linha de base proposta e a comparação ficam na pasta das medições.
        base = os.path.join(self.pasta, "linha_de_base_proposta.json")
        with redirect_stdout(io.StringIO()):
            self.assertEqual(cd.main(["--criar-linha-de-base", self.pasta, "--saida", base]), 0)
            comparacao = os.path.join(self.pasta, "comparacao.json")
            self.assertEqual(cd.main(["--base", base, "--medicao", self.pasta, "--json", comparacao]), 0)
            self.assertEqual(cd.main(["--base", base, "--medicao", self.pasta]), 0)
        self.assertEqual(sorted(cd.carregar_medicao(self.pasta)), sorted(self.base["perfis"]))

    def test_linha_de_comando_relatorio_e_codigo(self):
        base = os.path.join(self.pasta, "..", os.path.basename(self.pasta) + "_base.json")
        saida = io.StringIO()
        with redirect_stdout(saida):
            self.assertEqual(cd.main(["--criar-linha-de-base", self.pasta, "--saida", base]), 0)
            relatorio = os.path.join(self.pasta, "relatorio.md")
            self.assertEqual(cd.main(["--base", base, "--medicao", self.pasta, "--relatorio", relatorio]), 0)
            ruim = copy.deepcopy(MEDICAO)
            ruim["resultado"]["draw_calls_mediana"] = 200.0
            self.gravar("computador", ruim)
            self.assertEqual(cd.main(["--base", base, "--medicao", self.pasta]), 1)
        os.remove(base)
        with open(relatorio, encoding="utf-8") as f:
            self.assertIn("APROVADO", f.read())

    def test_linha_de_base_versionada_e_valida(self):
        caminho = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "versoes", "0.11-alpha",
                               "desempenho", "linha_de_base.json")
        if not os.path.exists(caminho):
            self.skipTest("linha de base ainda não gravada")
        with open(caminho, encoding="utf-8") as f:
            base = json.load(f)
        self.assertEqual(set(base["perfis"]), set(cd.PERFIS))
        for dados in base["perfis"].values():
            self.assertTrue(dados["resultado"]["estavel"])
            self.assertGreaterEqual(dados["resultado"]["inimigos_mediana"], 240 * cd.LIMITE_CENARIO)


if __name__ == "__main__":
    unittest.main()
