// The three pictures of the page for the phone, for docs-pictures.sh. Usage: node docs-phone.js ADDRESS FOLDER dark|light
const browser = require("puppeteer-core"), [,, address, folder, theme] = process.argv
;(async () => {
  const b = await browser.launch({ executablePath: "/usr/bin/google-chrome", args: ["--no-sandbox", "--hide-scrollbars"], headless: true })
  const p = await b.newPage(), wait = ms => new Promise(done => setTimeout(done, ms))
  await p.setUserAgent("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Version/18.0 Mobile/15E148 Safari/604.1")
  await p.emulateMediaFeatures([{ name: "prefers-color-scheme", value: theme }]); await p.setViewport({ width: 390, height: 760, deviceScaleFactor: 2, hasTouch: true, isMobile: true })
  // The folder of the check and the name of the computer it runs on say nothing to a reader.
  const shot = async name => {
    await p.evaluate(() => { const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); while (w.nextNode()) w.currentNode.data = w.currentNode.data.replace(/\/tmp\/\S*?\/work(?=\/|$)/, "/home/sam").replace(localStorage.getItem("machine") || "\0", "workstation") })
    await p.screenshot({ path: `${folder}/${theme}-phone-${name}.png` })
  }
  await p.goto(address); await wait(500); await shot("pair"); await p.click("button.go"); await p.waitForFunction(() => [...document.querySelectorAll("button.row")].some(r => r.textContent.includes("needs you"))); await wait(500); await shot("list")
  await p.evaluate(() => [...document.querySelectorAll("button.row")].find(r => r.textContent.includes("needs you")).click()); await wait(1500); await shot("pane"); await b.close()
})()
