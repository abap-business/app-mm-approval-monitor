import {chromium} from "playwright";
import {serve} from "./serve.mjs";
import assert from "node:assert/strict";


const server = process.env.DEMO_URL ? null : await serve(0);
const url = process.env.DEMO_URL || "http://127.0.0.1:" + server.address().port + "/app-mm-approval-monitor/";
let browser, page;
try {
  browser = await chromium.launch();
  page = await browser.newPage({viewport: {width: 1600, height: 1000}});
  const failures = [];
  page.on("pageerror", error => failures.push(error.message));
  page.on("console", msg => {
    if (msg.type() === "error") console.error(msg.text().slice(0, 400));
  });
  page.on("request", req => {
    if (req.method() === "POST") failures.push("Unexpected network POST " + req.url());
  });
  const click = name => page.getByRole("button", {name, exact: true}).first().click();
  const visible = text => page.getByText(text, {exact: false}).first().waitFor({timeout: 90000});
  await page.goto(url, {waitUntil: "domcontentloaded"});
  await visible("Open items: 2");
  const first = page.getByRole("textbox").first();
  await first.fill("20260621");
  await click("Review queue");
  await visible("Open items: 3");
  await first.fill("");
  await click("Review queue");
  await visible("No results");
  await click("Example");
  await visible("Open items: 2");
  const rows = page.getByRole("checkbox");
  assert.equal(await rows.count(), 4);
  await click("Add row");
  await visible("Fill in the new first row");
  assert.equal(await rows.count(), 5);
  await rows.first().click();
  await click("Remove marked");
  await visible("Open items: 2");
  assert.equal(await rows.count(), 4);
  assert.deepEqual(failures, []);
  console.log(url, "sample, edit, invalid input and reset passed");
} catch (error) {
  console.error(await page?.locator("body").innerText({timeout: 3000}).catch(() => ""));
  throw error;
} finally {
  await browser?.close();
  server?.close();
}
