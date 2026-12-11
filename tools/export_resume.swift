// Exports resume.html to docs/jborthwick_resume.pdf as one US Letter page.
// Run from the repo root:  swift tools/export_resume.swift
// Uses WebKit (built into macOS), so SF Pro renders exactly as in Safari.
import AppKit
import WebKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let source = root.appendingPathComponent("resume.html")
let output = root.appendingPathComponent("docs/jborthwick_resume.pdf")

// Letter at CSS resolution: 8.5in × 11in at 96px per inch.
let pageCSS = CGSize(width: 816, height: 1056)
let pagePt = CGSize(width: 612, height: 792)

final class Exporter: NSObject, WKNavigationDelegate {
    let web = WKWebView(frame: CGRect(origin: .zero, size: pageCSS))
    var done = false

    func start() {
        // Always render light, even when the Mac is in dark mode, so the
        // page's prefers-color-scheme: dark styles never reach the PDF.
        // (EXPORT_APPEARANCE=dark is only for testing that this works.)
        let dark = ProcessInfo.processInfo.environment["EXPORT_APPEARANCE"] == "dark"
        web.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        web.navigationDelegate = self
        web.loadFileURL(source, allowingReadAccessTo: root)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Match the print layout, wait for fonts, then measure the page.
        let js = """
        document.documentElement.style.background = 'none';
        document.body.style.paddingBottom = '0';
        document.querySelectorAll('.download').forEach(el => el.remove());
        const p = document.querySelector('.page');
        p.style.margin = '0'; p.style.boxShadow = 'none';
        await document.fonts.ready;
        return p.scrollHeight;
        """
        webView.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { result in
            let height = (try? result.get()) as? Double ?? 0
            if height > Double(pageCSS.height) + 0.5 {
                print("Warning: content is \(Int(height - Double(pageCSS.height)))px taller than one page.")
            }
            let config = WKPDFConfiguration()
            config.rect = CGRect(origin: .zero, size: pageCSS)
            webView.createPDF(configuration: config) { pdf in
                switch pdf {
                case .success(let data): self.writeLetter(data)
                case .failure(let error): print("PDF failed: \(error)")
                }
                self.done = true
            }
        }
    }

    // WebKit's PDF is sized in CSS pixels; redraw it at 612×792pt, keeping vectors.
    func writeLetter(_ data: Data) {
        guard let provider = CGDataProvider(data: data as CFData),
              let doc = CGPDFDocument(provider), let page = doc.page(at: 1) else { return print("Could not read PDF") }
        var box = CGRect(origin: .zero, size: pagePt)
        let info = [kCGPDFContextTitle: "Jeremy Borthwick – Résumé", kCGPDFContextAuthor: "Jeremy Borthwick"] as CFDictionary
        guard let ctx = CGContext(output as CFURL, mediaBox: &box, info) else { return print("Could not write PDF") }
        ctx.beginPDFPage(nil)
        let src = page.getBoxRect(.mediaBox)
        ctx.scaleBy(x: pagePt.width / src.width, y: pagePt.height / src.height)
        ctx.drawPDFPage(page)
        ctx.endPDFPage()
        ctx.closePDF()
        print("Wrote \(output.path)")
    }
}

let exporter = Exporter()
exporter.start()
while !exporter.done && RunLoop.main.run(mode: .default, before: .distantFuture) {}
