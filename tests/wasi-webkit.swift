// Run from the repository root on macOS after make wasi:
// swift tests/wasi-webkit.swift
import Cocoa
import WebKit

class BrowserTest: NSObject, WKNavigationDelegate {
    func webView(_ view: WKWebView, didFinish navigation: WKNavigation!) {
        view.callAsyncJavaScript("""
            const transfer = new DataTransfer()
            transfer.items.add(new File([assets.examples.utf8], 'demo.sim'))
            picker.files = transfer.files
            await picker.onchange()
            if (source.value !== assets.examples.utf8 || filename.value !== 'demo.sim')
              throw Error('UTF-8 import failed')
            source.value += '  '
            filename.value = 'edited'
            let saved
            document.addEventListener('click', event => {
              if (event.target.tagName === 'A') {
                event.preventDefault()
                saved = event.target
              }
            })
            downloadSource()
            const copy = await (await fetch(saved.href)).text()
            if (saved.download !== 'edited.sim' || copy !== assets.examples.utf8 + '  ')
              throw Error('UTF-8 download failed')
            const cases = {
              recursive: '5040/7',
              hello: 'Hello, World',
              factorial: '6! = 720',
              array: '4 1 0 1 4',
              points: '8 5',
              utf8: 'é中😀',
              invalid: 'SIM525 E'
            }
            for (const [name, expected] of Object.entries(cases)) {
              source.value = name === 'invalid' ? 'begin @ end' : assets.examples[name]
              run.click()
              while (worker) await new Promise(resolve => setTimeout(resolve, 50))
              const status = name === 'invalid' ? 'Error' : 'Finished'
              if (byId('status').textContent !== status || !output.textContent.includes(expected))
                throw Error(name + ' produced ' + output.textContent.slice(0, 200))
            }
            return 'WebKit examples and diagnostics passed'
            """, arguments: [:], in: nil, in: .page) { result in
            switch result {
            case .success(let message): print(message); exit(0)
            case .failure(let error): print(error); exit(1)
            }
        }
    }
}

let app = NSApplication.shared
let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 900, height: 600))
let file = URL(fileURLWithPath: FileManager.default.currentDirectoryPath + "/build/wasi/simula.html")
let test = BrowserTest()
web.navigationDelegate = test
web.loadFileURL(file, allowingReadAccessTo: file)
DispatchQueue.main.asyncAfter(deadline: .now() + 45) {
    print("WebKit test timed out")
    exit(1)
}
app.run()
