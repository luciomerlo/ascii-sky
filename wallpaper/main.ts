import far from "../assets/clouds-far.webp";
import near from "../assets/clouds-near.webp";
import dark from "../assets/sky-dark.webp";
import light from "../assets/sky-light.webp";
import text from "../assets/sky.txt";
import { mountSky, SKY_HEIGHT, type SkyTheme, sky as size } from "../src/index.ts";

// 4/3 turns the 6 x 9.75 cell into whole 8 x 13 pixels: sharp, and 44% fewer cells to shade.
const LEAST_SCALE = 4 / 3;
const scale = Math.max(LEAST_SCALE, innerHeight / SKY_HEIGHT);

const canvas = document.querySelector("canvas") as HTMLCanvasElement;
const fit = (): void => {
  // An even number of whole columns, spilling over both sides, leaves no bare strip.
  const pair = 2 * size.cellWidth * scale;
  const width = Math.ceil(innerWidth / pair) * pair;
  canvas.style.width = `${width}px`;
  canvas.style.left = `${Math.floor((innerWidth - width) / 2)}px`;
};
fit();
addEventListener("resize", fit);

const themeNow = (): SkyTheme =>
  (document.documentElement.dataset.theme as SkyTheme | undefined) ?? "light";
const mounted = mountSky(canvas, {
  assets: { text, light, dark, near, far },
  theme: themeNow(),
  scale,
});

// Called by the host program.
Object.assign(globalThis, {
  setSky: (theme: SkyTheme, paused: boolean): void => {
    document.documentElement.dataset.theme = theme;
    mounted.setTheme(theme);
    mounted.setPaused(paused);
  },
});
