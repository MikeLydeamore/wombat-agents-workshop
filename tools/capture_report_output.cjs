// Capture the actual rendered report figure for the introductory slides.
// First run Rscript run_pipeline.R in the analytical project.
const { chromium } = require("playwright");
const fs = require("node:fs");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

async function main() {
  const root = path.resolve(__dirname, "..");
  const html = path.join(root, "melb-pedestrian-forecasts/reports/weekly_report.html");
  if (!fs.existsSync(html)) throw new Error("Run the analytical pipeline first.");
  const directory = path.join(root, "slides/assets/outputs");
  fs.mkdirSync(directory, { recursive: true });
  const browser = await chromium.launch({ headless: true });
  try {
    const page = await browser.newPage({ viewport: { width: 1200, height: 900 } });
    await page.goto(pathToFileURL(html).href);
    const plot = page.locator(".main-container img");
    if (await plot.count() !== 1) {
      throw new Error("Expected one report figure; inspect the report before selecting an image.");
    }
    await plot.waitFor({ state: "visible" });
    await page.waitForFunction(() => {
      const image = document.querySelector("img");
      return image && image.complete && image.naturalWidth > 0;
    });
    await plot.screenshot({ path: path.join(directory, "weekly-report.png") });
    console.log("Captured the rendered report figure in slides/assets/outputs/weekly-report.png");
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
