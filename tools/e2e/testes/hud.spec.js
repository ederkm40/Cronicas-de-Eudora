// HUD responsivo (0.7-alpha) no jogo exportado: em cada perfil (computador, celular em pé e
// deitado) e em telas estreitas de celular, numa partida real com horda, fenda, várias armas e
// chefe, os blocos do HUD ficam dentro da tela e não se cobrem; tocar num ícone do arsenal
// abre os detalhes da build (e pausa); o botão de fechar volta ao jogo.
// Roda na build "Web QA" (ponte scripts/web_bridge.gd, que informa os retângulos do HUD em
// frações da tela). Os toques são reais (toque no celular, mouse no computador).
const { test, expect } = require("@playwright/test");
const { abrirPartida, estado, esperarEstado, comandos, centro, criarDedo } = require("./ajudantes");

// Margem de arredondamento (frações da tela).
const FOLGA = 0.002;

function dentro(ret) {
  return ret[0] >= -FOLGA && ret[1] >= -FOLGA && ret[0] + ret[2] <= 1 + FOLGA && ret[1] + ret[3] <= 1 + FOLGA;
}

function cobre(a, b) {
  const x = Math.min(a[0] + a[2], b[0] + b[2]) - Math.max(a[0], b[0]);
  const y = Math.min(a[1] + a[3], b[1] + b[3]) - Math.max(a[1], b[1]);
  return x > FOLGA && y > FOLGA;
}

// Pares de blocos que nunca podem se cobrir. Os que ficam DENTRO do topo (pausa, vida, xp,
// tempo e, na tela larga, chefe e aviso) não entram na conta contra o topo.
function conferirHud(hud, onde) {
  const b = hud.blocos;
  for (const [nome, ret] of Object.entries(b)) {
    expect(dentro(ret), `${onde}: o bloco "${nome}" sai da tela ${JSON.stringify(ret)}`).toBe(true);
  }
  for (const [i, chip] of hud.armas.entries()) {
    expect(dentro(chip), `${onde}: o ícone ${i} do arsenal sai da tela`).toBe(true);
  }
  const soltos = ["topo", "arsenal", "rodape", "evento"];
  if (!hud.largo) soltos.push("chefe", "aviso");
  const presentes = soltos.filter((nome) => b[nome]);
  for (let i = 0; i < presentes.length; i++) {
    for (let j = i + 1; j < presentes.length; j++) {
      const [x, y] = [presentes[i], presentes[j]];
      expect(cobre(b[x], b[y]), `${onde}: "${x}" cobre "${y}"`).toBe(false);
    }
  }
  // O campo de batalha continua dominante: o HUD de cima e o rodapé somam menos da metade da altura.
  const usados = presentes.map((nome) => b[nome][3]).reduce((s, h) => s + h, 0);
  expect(usados, `${onde}: o HUD ocupa ${(usados * 100).toFixed(0)}% da altura`).toBeLessThan(0.5);
}

async function prepararCombate(page) {
  await comandos(page, "hordas:0", "invulneravel:1", "armas", "horda:60", "fenda");
  await esperarEstado(page, (s) => s.hud.blocos.evento !== undefined, "a fenda deveria aparecer no HUD");
  await esperarEstado(page, (s) => s.hud.armas.length >= 4, "o arsenal deveria mostrar as 3 armas e o Build");
}

test("HUD cabe na tela em combate intenso e com o chefe", async ({ page }, testInfo) => {
  const erros = await abrirPartida(page, testInfo);
  await prepararCombate(page);
  const s = await estado(page);
  console.log(`HUD ${testInfo.project.name}: modo ${s.hud.modo}, largo ${s.hud.largo}`);
  conferirHud(s.hud, `${testInfo.project.name} (combate)`);

  await comandos(page, "chefe");
  await esperarEstado(page, (e) => e.chefe && e.hud.blocos.chefe !== undefined, "a barra do chefe deveria aparecer");
  conferirHud((await estado(page)).hud, `${testInfo.project.name} (chefe)`);
  expect(erros, erros.join("\n")).toEqual([]);
});

test("tocar no arsenal abre os detalhes da build e o fechar volta ao jogo", async ({ page }, testInfo) => {
  const erros = await abrirPartida(page, testInfo);
  await prepararCombate(page);
  const dedo = await criarDedo(page, testInfo);
  const antes = await estado(page);
  await dedo.tocar(await centro(page, antes.hud.armas[0]));
  await esperarEstado(page, (s) => s.hud.detalhes.aberto && s.pausado, "os detalhes deveriam abrir e pausar");
  const aberto = await estado(page);
  expect(aberto.hud.detalhes.texto, "os detalhes listam as armas").toContain("Armas");
  expect(aberto.esquivas, "tocar no arsenal não esquiva").toBe(antes.esquivas);
  expect(dentro(aberto.hud.detalhes.fechar), "o botão de fechar fica na tela").toBe(true);
  await dedo.tocar(await centro(page, aberto.hud.detalhes.fechar));
  await esperarEstado(page, (s) => !s.hud.detalhes.aberto && !s.pausado, "fechar deveria voltar ao jogo");
  expect(erros, erros.join("\n")).toEqual([]);
});

// Telas estreitas de celular: a janela do navegador muda de tamanho durante a partida e o HUD
// se reorganiza (o canvas acompanha a janela: canvas_resize_policy = 2).
const TELAS = [
  [320, 568],
  [360, 640],
  [390, 844],
  [720, 1280],
];

test("HUD se reorganiza em telas estreitas de celular", async ({ page }, testInfo) => {
  test.skip(testInfo.project.name !== "celular-retrato", "só no perfil de celular em pé");
  const erros = await abrirPartida(page, testInfo);
  await prepararCombate(page);
  for (const [largura, altura] of TELAS) {
    await page.setViewportSize({ width: largura, height: altura });
    await page.waitForTimeout(800);
    const s = await estado(page);
    // Lado curto abaixo de 600 px CSS é celular; 720×1280 já é tablet em pé (UiLayout.mode_for).
    const modo = Math.min(largura, altura) < 600 ? "celular_retrato" : "tablet";
    expect(s.hud.modo, `${largura}×${altura}: modo`).toBe(modo);
    conferirHud(s.hud, `${largura}×${altura}`);
  }
  await comandos(page, "xp:500");
  await esperarEstado(page, (s) => s.painel.aberto, "o level-up deveria abrir");
  const nivel = await estado(page);
  for (const cartao of nivel.painel.cartoes) {
    expect(dentro(cartao), "cartão do level-up dentro da tela").toBe(true);
  }
  expect(erros, erros.join("\n")).toEqual([]);
});
