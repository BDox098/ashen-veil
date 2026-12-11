import { chromium } from "playwright";
import { PNG } from "pngjs";

const url = process.env.SMOKE_URL || "http://127.0.0.1:4173/godot/";
const browserErrors = [];
const failedRequests = [];

const browser = await chromium.launch({
  headless: true,
  args: [
    "--no-sandbox",
    "--disable-dev-shm-usage",
    "--use-gl=angle",
    "--use-angle=swiftshader",
    "--enable-webgl",
    "--ignore-gpu-blocklist"
  ]
});

try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  page.on("pageerror", error => browserErrors.push(error.message));
  page.on("console", message => {
    if (message.type() === "error") browserErrors.push(message.text());
  });
  page.on("requestfailed", request => {
    failedRequests.push(`${request.url()} :: ${request.failure()?.errorText || "request failed"}`);
  });
  page.on("response", response => {
    if (response.status() >= 400) {
      failedRequests.push(`${response.status()} ${response.url()}`);
    }
  });

  const response = await page.goto(url, { waitUntil: "domcontentloaded", timeout: 60000 });
  if (!response || !response.ok()) {
    throw new Error(`Game page did not load successfully: HTTP ${response?.status() ?? "no response"}`);
  }

  await page.waitForSelector("canvas", { timeout: 30000 });
  await page.waitForTimeout(25000);

  const canvas = page.locator("canvas").first();
  const box = await canvas.boundingBox();
  if (!box || box.width < 100 || box.height < 100) {
    throw new Error(`Game canvas is missing or too small: ${JSON.stringify(box)}`);
  }

  const pngBuffer = await canvas.screenshot();
  const png = PNG.sync.read(pngBuffer);
  const colors = new Set();
  let luminanceSum = 0;
  let samples = 0;
  for (let y = 0; y < png.height; y += 6) {
    for (let x = 0; x < png.width; x += 6) {
      const i = (png.width * y + x) * 4;
      const r = png.data[i], g = png.data[i + 1], b = png.data[i + 2];
      colors.add(`${r >> 3},${g >> 3},${b >> 3}`);
      luminanceSum += 0.2126 * r + 0.7152 * g + 0.0722 * b;
      samples++;
    }
  }
  const averageLuminance = luminanceSum / Math.max(1, samples);
  console.log(JSON.stringify({
    url,
    canvas: { width: png.width, height: png.height },
    sampledColorBuckets: colors.size,
    averageLuminance: Number(averageLuminance.toFixed(2)),
    browserErrors,
    failedRequests
  }, null, 2));

  if (colors.size < 12 || averageLuminance < 3) {
    throw new Error("Canvas appears blank/black: screenshot has too little visual variation.");
  }
  if (browserErrors.length || failedRequests.length) {
    throw new Error("Browser reported JavaScript/console errors or failed resource requests.");
  }
  console.log("Godot Web smoke test passed: visible rendered frame detected.");
} finally {
  await browser.close();
}
