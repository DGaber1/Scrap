# Receipt scanning: setup steps

Unzip this folder at the root of the Scrap repo (the folder that contains `app/` and `Documentation/`). Paths match the repo, so files land in the right place. `ScpAppDependencies.swift` replaces the existing one in `app/Scrap2/Scrap2/App/`.

## 1. One-line change in ScpRootView.swift (app/Scrap2/Scrap2/App)

Find:

    ScpReceiptUploadView()

Replace with:

    ScpReceiptUploadView(dependencies: dependencies, kitchen: kitchen)

## 2. Add the new app files to the Xcode target

ScrapCore files are picked up automatically (Swift package). In Xcode, drag these into the Scrap2 target (tick "Add to targets: Scrap2"):

- Data/ScpVisionReceiptRecognizer.swift
- Features/ReceiptUpload/ScpDocumentCameraView.swift
- Features/ReceiptUpload/ScpReceiptUploadViewModel.swift
- (ScpReceiptUploadView.swift and ScpAppDependencies.swift are replacements; just let them overwrite)

## 3. Camera permission

Target > Info tab > add `Privacy - Camera Usage Description` (NSCameraUsageDescription):
"Scrap uses the camera to scan grocery receipts." Without this the app crashes when the camera opens.

## 4. Run the tests first

In `app/ScrapCore`: `swift test` (or Cmd+U in Xcode). ScpReceiptParserTests should pass.

## 5. Try it

- Simulator: Choose a photo. Drag a receipt photo onto the Simulator window to put it in Photos. Vision works in the Simulator. The document camera does not (real iPhone only), so the "Scan with camera" button is hidden there.
- Previews use InMemoryScpReceiptRecognizer, which returns a made-up receipt, so no photo is needed.

## 6. Tune it with real receipts (the important part)

1. Scan 5 to 10 real receipts from stores you use.
2. When a name is wrong, add the abbreviation to ScpReceiptAbbreviations.table.
3. When a row is wrongly kept or dropped, add a test to ScpReceiptParserTests that reproduces it, then adjust ScpReceiptParser.

## 7. Optional: run ScrapCore tests on a GitHub-hosted Mac

Copy `.github/workflows/test-scrapcore.yml`. Every push touching app/ScrapCore runs `swift test` on a macOS runner.

## Not done yet

- Prices are read but not saved: ScpPantryItem has no price field. Add `var price: Decimal?` to ScpPantryItem when you want cost tracking.
- Items are added to the fridge by default (the user can move them), with no expiration date.
- New on-screen strings are picked up by Xcode's string catalog (Localizable.xcstrings) on the next build.
