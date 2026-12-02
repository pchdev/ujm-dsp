#!/usr/bin/env node
// Builds every faust/pwa/*.dsp as a Progressive Web App in pwa/<name>/, with
// the Faust compiler of the faustwasm npm package (no online service, no
// native Faust needed). Each project is served at .../pwa/<name>/.
//
//   node scripts/build-pwa.mjs            # all the projects
//   node scripts/build-pwa.mjs ana        # only faust/pwa/ana.dsp
//
// A DSP that declares a voice count (e.g. declare options "[nvoices:8]") is
// built as a polyphonic instrument; its `effect`, if any, is picked up too.
// The pwa/ folder is published with the slides (see `resources` in slides.qmd).

import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const FAUSTWASM = "@grame/faustwasm@0.23.2";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const srcDir = path.join(root, "faust", "pwa");
const outDir = path.join(root, "pwa");

const escapeHtml = (s) => s.replace(/[&<>"']/g, (c) =>
    ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

/** Project name, from the evaluation template's header. */
function readInfo(file) {
    const src = fs.readFileSync(file, "utf8");
    const name = file.split(path.sep).pop().replace(/\.dsp$/, "");
    const title = src.match(/^\s*\/\/\s*Name of the project\s*:\s*(.+?)\s*$/mi)?.[1] || name;
    const poly = /nvoices\s*:\s*[1-9]/.test(src);
    return { name, title, poly };
}

function build(file) {
    const info = readInfo(file);
    const dest = path.join(outDir, info.name);
    fs.rmSync(dest, { recursive: true, force: true });
    const args = ["--yes", "-p", FAUSTWASM, "faust2wasm-ts", file, dest, "-pwa"];
    if (info.poly) args.push("-poly");
    console.log(`\n== ${info.name}${info.poly ? " (polyphonic)" : ""}`);
    execFileSync("npx", args, { stdio: "inherit", cwd: root });
    // Source maps are only useful to debug faustwasm itself: 900 KB per project.
    for (const f of ["faust-ui/index.css.map", "faust-ui/index.js.map", "faustwasm/index.js.map"])
        fs.rmSync(path.join(dest, f), { force: true });
    // Show the project's name in the browser tab instead of "Faust DSP".
    const html = path.join(dest, "index.html");
    fs.writeFileSync(html, fs.readFileSync(html, "utf8")
        .replace("<title>Faust DSP</title>", `<title>${escapeHtml(info.title)}</title>`));
    return info;
}

const all = fs.readdirSync(srcDir).filter((f) => f.endsWith(".dsp")).sort();
const only = process.argv.slice(2).map((n) => n.replace(/\.dsp$/, "") + ".dsp");
for (const f of only) if (!all.includes(f)) throw new Error(`No faust/pwa/${f}`);
fs.mkdirSync(outDir, { recursive: true });
for (const f of only.length ? only : all) build(path.join(srcDir, f));
