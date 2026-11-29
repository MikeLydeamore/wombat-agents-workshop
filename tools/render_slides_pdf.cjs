// Render the same Reveal deck as the website, without fragment duplication.
const { chromium } = require("playwright");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

async function main() {
  const root = path.resolve(__dirname, "..");
  const html = path.join(root, "slides/_output/index.html");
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
    if (errors.length) throw new Error(errors.join("\n"));
    const pdf = await page.pdf({
      path: path.join(root, "slides/_output/workshop.pdf"),
      preferCSSPageSize: true,
      printBackground: true,
    });
    const pages = (pdf.toString("latin1").match(/\/Type \/Page\b/g) || []).length;
    if (pages !== slides) throw new Error(`${slides} slides produced ${pages} PDF pages`);
    console.log(`PASS: ${slides}-page workshop PDF generated.`);
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
