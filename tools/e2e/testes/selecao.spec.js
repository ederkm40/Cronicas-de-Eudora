// Seleção de personagem e missão (0.8-alpha) no jogo exportado, com toques reais.
// Reproduz os bugs da 0.7: o resumo no alto ficava em "Personagem padrão"/"Partida padrão" e,
// no jogo exportado, mostrava "Vida: 0" e "Velocidade: 0,0 m/s". Confere também que a classe
// e a missão escolhidas são as da partida, e que o resumo cabe nas telas de celular.
const { test, expect } = require("@playwright/test");
const { abrirMenu, estado, esperarEstado, comandos, centro, criarDedo } = require("./ajudantes");

const FOLGA = 0.002;

async function tocarCartao(page, dedo, grupo, id) {
  await comandos(page, `ver:${grupo}:${id}`);
  await page.waitForTimeout(300);
  const alvo = (await estado(page)).menu.alvo;
  expect(alvo.length, `o cartão ${grupo}:${id} existe`).toBe(4);
  await dedo.tocar(await centro(page, alvo));
}

async function abrirTela(page, dedo, tela) {
  await page.waitForTimeout(300);
  await dedo.tocar(await centro(page, (await estado(page)).menu.botoes[tela]));
  await esperarEstado(page, (e) => e.menu.tela === tela, `deveria abrir ${tela}`);
}

test("seleção: o resumo segue a classe e a missão, e a partida usa a escolha", async ({ page }, testInfo) => {
  const erros = await abrirMenu(page);
  const dedo = await criarDedo(page, testInfo);
  await abrirTela(page, dedo, "personagens");
  let s = await estado(page);
  expect(s.menu.resumo_personagem, "Viajante: vida real (era 0 no jogo exportado)").toContain("Vida inicial: 100");
  expect(s.menu.resumo_personagem, "Viajante: velocidade real (era 0,0)").toContain("Velocidade: 5,0 m/s");

  await tocarCartao(page, dedo, "classe", "arqueiro");
  await esperarEstado(page, (e) => e.menu.classe === "arqueiro", "o Arqueiro deveria ser escolhido");
  s = await estado(page);
  expect(s.menu.resumo_personagem).toContain("Classe: Arqueiro");
  expect(s.menu.resumo_personagem).toContain("ESCOLHIDO");
  expect(s.menu.resumo_personagem).not.toContain("Personagem padrão");
  expect(s.menu.resumo_personagem).not.toMatch(/Vida inicial: 0\b/);
  expect(s.menu.resumo_personagem).not.toContain("Velocidade: 0,0");

  // Uma bloqueada só aparece no resumo, com o preço; a escolha não muda.
  await tocarCartao(page, dedo, "classe", "necromante");
  await esperarEstado(page, (e) => e.menu.resumo_personagem.includes("BLOQUEADO"), "o resumo mostra a bloqueada");
  expect((await estado(page)).menu.resumo_personagem).toContain("80 Ecos");
  expect((await estado(page)).menu.classe).toBe("arqueiro");

  await dedo.tocar(await centro(page, (await estado(page)).menu.voltar));
  await esperarEstado(page, (e) => e.menu.tela === "inicio" && e.menu.selecao.includes("Arqueiro"), "a inicial mostra o Arqueiro");

  await abrirTela(page, dedo, "missoes");
  await tocarCartao(page, dedo, "missao", "cacador");
  await esperarEstado(page, (e) => e.menu.missao === "cacador", "a missão Caçador deveria ser escolhida");
  s = await estado(page);
  expect(s.menu.resumo_missao).toContain("Caçador");
  expect(s.menu.resumo_missao).toContain("Objetivo: Derrotar 800 inimigos numa partida.");
  expect(s.menu.resumo_missao).toContain("+30 Ecos");
  expect(s.menu.resumo_missao).not.toContain("Partida padrão");

  // Volta às duas telas: a escolha continua.
  await dedo.tocar(await centro(page, s.menu.voltar));
  await esperarEstado(page, (e) => e.menu.tela === "inicio", "de volta à inicial");
  await abrirTela(page, dedo, "personagens");
  expect((await estado(page)).menu.resumo_personagem).toContain("Classe: Arqueiro");
  await dedo.tocar(await centro(page, (await estado(page)).menu.voltar));
  await esperarEstado(page, (e) => e.menu.tela === "inicio", "de volta à inicial");

  await page.waitForTimeout(300);
  await dedo.tocar(await centro(page, (await estado(page)).menu.jogar));
  await esperarEstado(page, (e) => e.tela === "partida", "JOGAR deveria abrir a partida");
  const partida = await estado(page);
  expect(partida.classe, "classe da partida").toBe("arqueiro");
  expect(partida.missao, "missão da partida").toBe("cacador");
  expect(erros, erros.join("\n")).toEqual([]);
});

const TELAS = [
  [320, 568],
  [360, 640],
  [390, 844],
  [412, 915],
  [720, 1280],
  [915, 412],
  [1366, 768],
];

test("seleção: o resumo cabe na largura de todas as telas", async ({ page }, testInfo) => {
  test.skip(testInfo.project.name !== "celular-retrato", "só no perfil de celular em pé");
  const erros = await abrirMenu(page);
  const dedo = await criarDedo(page, testInfo);
  await abrirTela(page, dedo, "personagens");
  for (const [largura, altura] of TELAS) {
    await page.setViewportSize({ width: largura, height: altura });
    await page.waitForTimeout(800);
    await comandos(page, "topo");
    const s = await estado(page);
    const r = s.menu.cartao_personagem;
    expect(r[0] >= -FOLGA && r[0] + r[2] <= 1 + FOLGA, `${largura}×${altura}: o resumo cabe na largura ${JSON.stringify(r)}`).toBe(true);
    expect(r[1] < 1, `${largura}×${altura}: o resumo começa na tela`).toBe(true);
    const v = s.menu.voltar;
    expect(v[1] >= -FOLGA && v[1] + v[3] <= 1 + FOLGA, `${largura}×${altura}: Voltar na tela`).toBe(true);
  }
  expect(erros, erros.join("\n")).toEqual([]);
});
