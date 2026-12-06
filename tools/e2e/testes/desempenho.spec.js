// Medição de desempenho (0.11-alpha) no jogo exportado de verdade, nos 3 formatos de tela.
// Usa a build de QA: o comando "medir_desempenho" da ponte de testes abre a cena de estresse
// (scenes/benchmark.tscn, fora da build publicada). A cena tira a ponte de cena, mede e escreve
// o relatório em window.__eudora_benchmark (texto JSON).
//
// Grava um JSON por formato em E2E_SAIDA_DESEMPENHO (padrão: test-results/desempenho-json/)
// e uma captura do meio da medição. A comparação com a linha de base é feita depois, pelo
// tools/desempenho/comparar_desempenho.py (no CI, no passo seguinte).
const fs = require("fs");
const os = require("os");
const path = require("path");
const { test, expect } = require("@playwright/test");
const { abrirMenu, comandos } = require("./ajudantes");

const saida = path.resolve(process.env.E2E_SAIDA_DESEMPENHO || path.join(__dirname, "..", "test-results", "desempenho-json"));

test("medição de desempenho na cena de estresse", async ({ page }, testInfo) => {
  test.setTimeout(240_000);
  const erros = await abrirMenu(page);
  const gl = await page.evaluate(() => {
    const c = document.createElement("canvas").getContext("webgl2");
    const ext = c && c.getExtension("WEBGL_debug_renderer_info");
    return c ? (ext ? c.getParameter(ext.UNMASKED_RENDERER_WEBGL) : c.getParameter(c.RENDERER)) : "indisponível";
  });
  console.log(`[${testInfo.project.name}] WebGL 2: ${gl}`);

  await comandos(page, "medir_desempenho");
  // Meio da medição: a cena está cheia (horda, chefe, lacaios). A captura fica como evidência.
  await page.waitForTimeout(20_000);
  const canvas = page.locator("#canvas");
  const caixa = await canvas.boundingBox();
  const tela = page.viewportSize();
  // Até 2 px de folga, como em jogo.spec.js: com DPR fracionário (2,625 no celular) o
  // canvas arredonda para baixo um pixel físico e a caixa CSS sai 1 px menor.
  expect(Math.abs(caixa.width - tela.width), "a imagem do jogo ocupa a largura toda").toBeLessThanOrEqual(2);
  expect(Math.abs(caixa.height - tela.height), "a imagem do jogo ocupa a altura toda").toBeLessThanOrEqual(2);
  fs.mkdirSync(saida, { recursive: true });
  await page.screenshot({ path: path.join(saida, `${testInfo.project.name}.png`) });

  await page.waitForFunction(() => typeof window.__eudora_benchmark === "string", null, { timeout: 180_000 });
  const texto = await page.evaluate(() => window.__eudora_benchmark);
  const relatorio = JSON.parse(texto);
  // Memória do navegador (só Chromium; aproximada: inclui a página toda, não só o jogo).
  const memoria = await page.evaluate(() =>
    performance.memory ? { usada_mb: performance.memory.usedJSHeapSize / 1048576 } : null);
  relatorio.ambiente.webgl = gl;
  // 0.12: no Web o Godot não informa o modelo da CPU (fica vazio). O navegador roda na mesma
  // máquina do Playwright, então o modelo vem do Node. Os runners do GitHub trocam de CPU entre
  // execuções: sem isso, uma diferença de máquina parecia regressão (ou melhora) do jogo.
  const cpus = os.cpus();
  if (!relatorio.ambiente.cpu && cpus.length) {
    relatorio.ambiente.cpu = cpus[0].model.trim();
    relatorio.ambiente.cpu_origem = "Node os.cpus() (máquina do navegador)";
  }
  relatorio.ambiente.nucleos_maquina = cpus.length;
  relatorio.ambiente.perfil = testInfo.project.name;
  relatorio.ambiente.viewport_css = [tela.width, tela.height];
  relatorio.ambiente.dpr = await page.evaluate(() => window.devicePixelRatio);
  relatorio.memoria.navegador_js_mb = memoria ? Math.round(memoria.usada_mb * 10) / 10 : null;
  relatorio.memoria.navegador_obs = "performance.memory do Chromium: aproximado, inclui a página toda";
  fs.writeFileSync(path.join(saida, `${testInfo.project.name}.json`), JSON.stringify(relatorio));

  const r = relatorio.resultado;
  console.log(
    `[${testInfo.project.name}] CPU ${relatorio.ambiente.cpu} | calibração ${relatorio.ambiente.calibracao_ms} ms | ` +
    `tela ${relatorio.ambiente.janela.join("x")} | FPS ${r.fps_medio} ` +
    `(1% mais lentos ${r.fps_1pct_baixo}) | quadro ${r.quadro_ms_medio} ms, P95 ${r.quadro_ms_p95} ms | ` +
    `draw calls ${r.draw_calls_mediana} | inimigos ${r.inimigos_mediana} | estável ${r.estavel} (CV ${r.cv_quadro})`,
  );
  // O cenário precisa ter acontecido: horda cheia, chefe e lacaios em cena.
  expect(r.inimigos_mediana, "horda perto do alvo").toBeGreaterThanOrEqual(relatorio.cenario.horda_alvo * 0.9);
  expect(r.lacaios_mediana, "lacaios em cena").toBeGreaterThan(0);
  expect(relatorio.ambiente.web).toBe(true);
  expect(relatorio.ambiente.renderizador).toBe("gl_compatibility");
  expect(erros, `erros no console: ${erros.join(" | ")}`).toEqual([]);
});
