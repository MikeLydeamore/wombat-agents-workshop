// Render the same Reveal deck as the website, without fragment duplication.
const { chromium } = require("playwright");
const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

async function main() {
  const root = path.resolve(__dirname, "..");
  const html = path.join(root, "slides/_output/index.html");
  const manifest = JSON.parse(fs.readFileSync(path.join(root, "activities.json"), "utf8"));
  const patchDownload = "worktree-fallbacks.zip";
  execFileSync("python3", [
    "-m", "zipfile", "-c", path.join(root, "slides/_output", patchDownload),
    "fallbacks",
  ], { cwd: root, stdio: "inherit" });
  const browser = await chromium.launch({ headless: true });
  try {
    const page = await browser.newPage();
    const errors = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.goto(pathToFileURL(html).href);
    await page.waitForFunction(() => window.Reveal && Reveal.isReady());
    const slides = await page.evaluate(() => Reveal.getSlides().length);
    if (!slides) throw new Error("No slides found in the rendered deck");
    await page.goto(pathToFileURL(html).href + "?print-pdf");
    await page.waitForFunction(
      (count) => document.querySelectorAll(".pdf-page").length === count,
      slides
    );
    await page.evaluate(() => document.fonts.ready);
    // The standalone PDF must point at the public download, not a build path.
    await page.evaluate(({ filename, url }) => {
      for (const link of document.querySelectorAll(`a[href="${filename}"]`)) {
        link.href = url;
      }
    }, {
      filename: patchDownload,
      url: new URL(`slides/${patchDownload}`, manifest.notes_base_url).href,
    });
    if (errors.length) throw new Error(errors.join("\n"));
    const pdf = await page.pdf({
      path: path.join(root, "slides/_output/workshop.pdf"),
      preferCSSPageSize: true,
      printBackground: true,
    });
    const pages = (pdf.toString("latin1").match(/\/Type \/Page\b/g) || []).length;
    if (pages !== slides) throw new Error(`${slides} slides produced ${pages} PDF pages`);
    console.log(`PASS: ${slides}-page workshop PDF generated.`);
    console.log(`PASS: ${patchDownload} packaged for download.`);
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
